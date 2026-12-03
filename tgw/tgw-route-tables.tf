# Two Transit Gateway route tables:
#   shared: associated with B, knows every VPC
#   spokes: associated with A and C, knows B (and each other, unless isolate_spokes)

resource "aws_ec2_transit_gateway_route_table" "shared" {
  transit_gateway_id = aws_ec2_transit_gateway.hub.id

  tags = {
    Name    = "${local.env}-tgwrt-${local.reg}-shared"
    Service = "transitGatewayRouteTable"
    Purpose = "transitGateway"
  }
}

resource "aws_ec2_transit_gateway_route_table" "spokes" {
  transit_gateway_id = aws_ec2_transit_gateway.hub.id

  tags = {
    Name    = "${local.env}-tgwrt-${local.reg}-spokes"
    Service = "transitGatewayRouteTable"
    Purpose = "transitGateway"
  }
}

locals {
  # Which route table each attachment uses for its lookups
  associations = {
    a = aws_ec2_transit_gateway_route_table.spokes.id
    b = aws_ec2_transit_gateway_route_table.shared.id
    c = aws_ec2_transit_gateway_route_table.spokes.id
  }

  # Which attachments advertise their CIDR into which route table
  spoke_propagations = var.isolate_spokes ? ["b"] : ["a", "b", "c"]

  propagations = merge(
    { for k in ["a", "c"] : "shared-${k}" => { rt = aws_ec2_transit_gateway_route_table.shared.id, vpc = k } },
    { for k in local.spoke_propagations : "spokes-${k}" => { rt = aws_ec2_transit_gateway_route_table.spokes.id, vpc = k } },
  )
}

resource "aws_ec2_transit_gateway_route_table_association" "this" {
  for_each = local.associations

  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.this[each.key].id
  transit_gateway_route_table_id = each.value
}

resource "aws_ec2_transit_gateway_route_table_propagation" "this" {
  for_each = local.propagations

  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.this[each.value.vpc].id
  transit_gateway_route_table_id = each.value.rt
}
