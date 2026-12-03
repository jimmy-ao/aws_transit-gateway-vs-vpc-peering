output "transit_gateway_id" {
  value = aws_ec2_transit_gateway.hub.id
}

output "tgw_route_table_ids" {
  value = {
    shared = aws_ec2_transit_gateway_route_table.shared.id
    spokes = aws_ec2_transit_gateway_route_table.spokes.id
  }
}

output "instance_a_id" {
  description = "Connect with: aws ec2-instance-connect ssh --instance-id <id> --connection-type eice"
  value       = module.vpc_a.instance_id
}

output "instance_b_id" {
  value = module.vpc_b.instance_id
}

output "eice_id" {
  value = module.vpc_a.eice_id
}

output "instance_b_ip" {
  value = module.vpc_b.instance_private_ip
}

output "instance_c_ip" {
  value = module.vpc_c.instance_private_ip
}
