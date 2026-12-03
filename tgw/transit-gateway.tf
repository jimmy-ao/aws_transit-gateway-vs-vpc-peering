# Transit Gateway, its VPC attachments and the dedicated /28 attachment subnets

locals {
  vpcs = {
    a = { vpc_id = module.vpc_a.vpc_id, cidr = local.cidr_a, route_table_id = module.vpc_a.route_table_id }
    b = { vpc_id = module.vpc_b.vpc_id, cidr = local.cidr_b, route_table_id = module.vpc_b.route_table_id }
    c = { vpc_id = module.vpc_c.vpc_id, cidr = local.cidr_c, route_table_id = module.vpc_c.route_table_id }
  }
}

resource "aws_ec2_transit_gateway" "hub" {
  description     = "VPC roundabout"
  amazon_side_asn = 64512

  # We manage associations and propagations ourselves, explicitly.
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"

  auto_accept_shared_attachments = "disable"
  dns_support                    = "enable"

  tags = {
    Name    = "${local.env}-tgw-${local.reg}-hub"
    Service = "transitGateway"
    Purpose = "transitGateway"
  }
}

# One small subnet per VPC, only for the attachment ENI (10.x.0.0/28).
resource "aws_subnet" "tgw" {
  for_each = local.vpcs

  vpc_id               = each.value.vpc_id
  cidr_block           = cidrsubnet(each.value.cidr, 12, 0)
  availability_zone_id = var.az_id

  tags = {
    Name    = "${local.env}-subnet-${local.reg}-${each.key}-tgw"
    Service = "subnet"
    Purpose = "transitGateway"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  for_each = local.vpcs

  transit_gateway_id = aws_ec2_transit_gateway.hub.id
  vpc_id             = each.value.vpc_id
  subnet_ids         = [aws_subnet.tgw[each.key].id]
  dns_support        = "enable"

  transit_gateway_default_route_table_association = false
  transit_gateway_default_route_table_propagation = false

  tags = {
    Name    = "${local.env}-tgwa-${local.reg}-${each.key}"
    Service = "transitGatewayVpcAttachment"
    Purpose = "transitGateway"
  }
}

# Every VPC sends the whole lab range (10.0.0.0/8) to the hub.
# The Transit Gateway route tables decide what actually gets through.
resource "aws_route" "to_tgw" {
  for_each = local.vpcs

  route_table_id         = each.value.route_table_id
  destination_cidr_block = "10.0.0.0/8"
  transit_gateway_id     = aws_ec2_transit_gateway.hub.id

  depends_on = [aws_ec2_transit_gateway_vpc_attachment.this]
}
