# Path 1: A <-> B over VPC peering

resource "aws_vpc_peering_connection" "a_b" {
  vpc_id      = module.vpc_a.vpc_id
  peer_vpc_id = module.vpc_b.vpc_id
  auto_accept = true

  tags = {
    Name    = "${local.env}-pcx-${local.reg}-a-b"
    Service = "vpcPeeringConnection"
    Purpose = "mtuLab"
  }
}

resource "aws_route" "a_to_b" {
  route_table_id            = module.vpc_a.route_table_id
  destination_cidr_block    = local.cidr_b
  vpc_peering_connection_id = aws_vpc_peering_connection.a_b.id
}

resource "aws_route" "b_to_a" {
  route_table_id            = module.vpc_b.route_table_id
  destination_cidr_block    = local.cidr_a
  vpc_peering_connection_id = aws_vpc_peering_connection.a_b.id
}
