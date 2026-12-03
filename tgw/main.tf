# Three VPCs, same CIDRs as the peering stack: A (our way in), B (shared), C (spoke)

module "vpc_a" {
  source = "../modules/lab-vpc"

  env           = local.env
  reg           = local.reg
  name          = "a"
  purpose       = "transitGateway"
  cidr_block    = local.cidr_a
  az_id         = var.az_id
  instance_type = var.instance_type
  create_eice   = true # our way in

  # Lets us SSH into B and C through the Transit Gateway, for the tests.
  eice_extra_ssh_cidrs = [local.cidr_b, local.cidr_c]

  # A only needs to accept replies; stateful SGs handle that.
  allowed_ingress_cidrs = []
}

module "vpc_b" {
  source = "../modules/lab-vpc"

  env           = local.env
  reg           = local.reg
  name          = "b"
  purpose       = "transitGateway"
  cidr_block    = local.cidr_b
  az_id         = var.az_id
  instance_type = var.instance_type

  allowed_ingress_cidrs = [local.cidr_a, local.cidr_c]
}

module "vpc_c" {
  source = "../modules/lab-vpc"

  env           = local.env
  reg           = local.reg
  name          = "c"
  purpose       = "transitGateway"
  cidr_block    = local.cidr_c
  az_id         = var.az_id
  instance_type = var.instance_type

  # Open to A and B on purpose: when segmentation blocks A, the SG is not the reason.
  allowed_ingress_cidrs = [local.cidr_a, local.cidr_b]
}
