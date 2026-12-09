# Path 2: A <-> C over a Transit Gateway (one route table, nothing fancy)

locals {
  tgw_vpcs = {
    a = { vpc_id = module.vpc_a.vpc_id, cidr = local.cidr_a, route_table_id = module.vpc_a.route_table_id, peer_cidr = local.cidr_c }
    c = { vpc_id = module.vpc_c.vpc_id, cidr = local.cidr_c, route_table_id = module.vpc_c.route_table_id, peer_cidr = local.cidr_a }
  }
}

resource "aws_ec2_transit_gateway" "hub" {
  description = "MTU lab hub"

  default_route_table_association = "disable"
  default_route_table_propagation = "disable"
  auto_accept_shared_attachments  = "disable"
  dns_support                     = "enable"

  tags = {
    Name    = "${local.env}-tgw-${local.reg}-mtu"
    Service = "transitGateway"
    Purpose = "mtuLab"
  }
}

resource "aws_subnet" "tgw" {
  for_each = local.tgw_vpcs

  vpc_id               = each.value.vpc_id
  cidr_block           = cidrsubnet(each.value.cidr, 12, 0)
  availability_zone_id = var.az_id

  tags = {
    Name    = "${local.env}-subnet-${local.reg}-${each.key}-tgw"
    Service = "subnet"
    Purpose = "mtuLab"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  for_each = local.tgw_vpcs

  transit_gateway_id = aws_ec2_transit_gateway.hub.id
  vpc_id             = each.value.vpc_id
  subnet_ids         = [aws_subnet.tgw[each.key].id]

  transit_gateway_default_route_table_association = false
  transit_gateway_default_route_table_propagation = false

  tags = {
    Name    = "${local.env}-tgwa-${local.reg}-mtu-${each.key}"
    Service = "transitGatewayVpcAttachment"
    Purpose = "mtuLab"
  }
}

resource "aws_ec2_transit_gateway_route_table" "this" {
  transit_gateway_id = aws_ec2_transit_gateway.hub.id

  tags = {
    Name    = "${local.env}-tgwrt-${local.reg}-mtu"
    Service = "transitGatewayRouteTable"
    Purpose = "mtuLab"
  }
}

resource "aws_ec2_transit_gateway_route_table_association" "this" {
  for_each = local.tgw_vpcs

  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.this[each.key].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.this.id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "this" {
  for_each = local.tgw_vpcs

  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.this[each.key].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.this.id
}

resource "aws_route" "to_tgw" {
  for_each = local.tgw_vpcs

  route_table_id         = each.value.route_table_id
  destination_cidr_block = each.value.peer_cidr
  transit_gateway_id     = aws_ec2_transit_gateway.hub.id

  depends_on = [aws_ec2_transit_gateway_vpc_attachment.this]
}
