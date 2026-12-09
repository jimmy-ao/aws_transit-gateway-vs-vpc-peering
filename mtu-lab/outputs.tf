output "instance_a_id" {
  description = "Connect with: aws ec2-instance-connect ssh --instance-id <id> --connection-type eice"
  value       = module.vpc_a.instance_id
}

output "ip_b_via_peering" {
  value = module.vpc_b.instance_private_ip
}

output "ip_c_via_tgw" {
  value = module.vpc_c.instance_private_ip
}
