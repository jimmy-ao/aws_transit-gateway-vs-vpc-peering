# Private route table (peering routes are added by the root stack)

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name    = "${format(local.prefix, "rt")}-private"
    Service = "routeTable"
    Purpose = var.purpose
  }
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}