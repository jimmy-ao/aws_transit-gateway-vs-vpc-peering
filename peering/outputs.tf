output "peering_connection_id" {
  value = aws_vpc_peering_connection.a_b.id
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
  value = var.transitivity_demo ? module.vpc_c[0].instance_private_ip : null
}
