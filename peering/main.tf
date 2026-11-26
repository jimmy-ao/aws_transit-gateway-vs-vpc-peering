# 

module "vpc_a" {
  source = "../modules/lab-vpc"

  env           = local.env
  reg           = local.reg
  name          = "a"
  purpose       = "vpcPeering"
  cidr_block    = local.cidr_a
  az_id         = var.az_id
  instance_type = var.instance_type
  create_eice   = true # our way in

  # Also lets us SSH into B over the peering, for the control test.
  eice_extra_ssh_cidrs = [local.cidr_b]

  # A only needs to accept replies; stateful SGs handle that.
  allowed_ingress_cidrs = []
}

module "vpc_b" {
  source = "../modules/lab-vpc"

  env           = local.env
  reg           = local.reg
  name          = "b"
  purpose       = "vpcPeering"
  cidr_block    = local.cidr_b
  az_id         = var.az_id
  instance_type = var.instance_type

  allowed_ingress_cidrs = var.transitivity_demo ? [local.cidr_a, local.cidr_c] : [local.cidr_a]
}

module "vpc_c" {
  source = "../modules/lab-vpc"
  count  = var.transitivity_demo ? 1 : 0

  env           = local.env
  reg           = local.reg
  name          = "c"
  purpose       = "transitivityDemo"
  cidr_block    = local.cidr_c
  az_id         = var.az_id
  instance_type = var.instance_type

  # Wide open to A and B on purpose: if A can't reach C, the SG is not the reason.
  allowed_ingress_cidrs = [local.cidr_a, local.cidr_b]
}
