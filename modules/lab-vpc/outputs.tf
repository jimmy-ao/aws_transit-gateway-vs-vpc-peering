output "vpc_id" {
  value = aws_vpc.this.id
}

output "cidr_block" {
  value = aws_vpc.this.cidr_block
}

output "route_table_id" {
  value = aws_route_table.private.id
}

output "instance_id" {
  value = aws_instance.test.id
}

output "instance_private_ip" {
  value = aws_instance.test.private_ip
}

output "eice_id" {
  value = var.create_eice ? aws_ec2_instance_connect_endpoint.this[0].id : null
}
