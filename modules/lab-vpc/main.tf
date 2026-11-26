# A small, private-only lab VPC: one subnet, one route table, one test instance.
# No internet gateway, no NAT. Access goes through an EC2 Instance Connect Endpoint.

locals {
  prefix = "${var.env}-%s-${var.reg}-${var.name}"
}

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}
