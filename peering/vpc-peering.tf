

### Peering A <-> B

resource "aws_vpc_peering_connection" "a_b" {
  vpc_id      = module.vpc_a.vpc_id # requester
  peer_vpc_id = module.vpc_b.vpc_id # accepter
  auto_accept = true                # same account + same Region only

  tags = {
    Name    = "${local.env}-pcx-${local.reg}-a-b"
    Service = "vpcPeeringConnection"
    Purpose = "vpcPeering"
  }
}

resource "aws_vpc_peering_connection_options" "a_b" {
  vpc_peering_connection_id = aws_vpc_peering_connection.a_b.id

  requester {
    allow_remote_vpc_dns_resolution = true
  }

  accepter {
    allow_remote_vpc_dns_resolution = true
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

### Peering B <-> C

resource "aws_vpc_peering_connection" "b_c" {
  count = var.transitivity_demo ? 1 : 0

  vpc_id      = module.vpc_b.vpc_id
  peer_vpc_id = module.vpc_c[0].vpc_id
  auto_accept = true

  tags = {
    Name    = "${local.env}-pcx-${local.reg}-b-c"
    Service = "vpcPeeringConnection"
    Purpose = "transitivityDemo"
  }
}

resource "aws_route" "b_to_c" {
  count = var.transitivity_demo ? 1 : 0

  route_table_id            = module.vpc_b.route_table_id
  destination_cidr_block    = local.cidr_c
  vpc_peering_connection_id = aws_vpc_peering_connection.b_c[0].id
}

resource "aws_route" "c_to_b" {
  count = var.transitivity_demo ? 1 : 0

  route_table_id            = module.vpc_c[0].route_table_id
  destination_cidr_block    = local.cidr_b
  vpc_peering_connection_id = aws_vpc_peering_connection.b_c[0].id
}

# The "clever" route: send C-bound traffic from A into pcx-a-b and hope B forwards it.
# AWS accepts the route. B will not forward the packets. That's the whole point.

resource "aws_route" "a_to_c_via_b" {
  count = var.transitivity_demo ? 1 : 0

  route_table_id            = module.vpc_a.route_table_id
  destination_cidr_block    = local.cidr_c
  vpc_peering_connection_id = aws_vpc_peering_connection.a_b.id
}
