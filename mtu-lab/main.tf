# One client, two paths:
#   A -> B over VPC peering    (MTU 9001 end to end)
#   A -> C over Transit Gateway (MTU 8500 in the hub)

module "vpc_a" {
  source = "../modules/lab-vpc"

  env           = local.env
  reg           = local.reg
  name          = "a"
  purpose       = "mtuLab"
  cidr_block    = local.cidr_a
  az_id         = var.az_id
  instance_type = var.instance_type
  create_eice   = true # our way in
  allow_pmtud   = var.allow_pmtud

  # A only needs to accept replies; stateful SGs handle that.
  allowed_ingress_cidrs = []
}

module "vpc_b" {
  source = "../modules/lab-vpc"

  env           = local.env
  reg           = local.reg
  name          = "b"
  purpose       = "mtuLab"
  cidr_block    = local.cidr_b
  az_id         = var.az_id
  instance_type = var.instance_type
  allow_pmtud   = var.allow_pmtud
  test_file_mb  = var.test_file_mb

  allowed_ingress_cidrs = [local.cidr_a]
}

module "vpc_c" {
  source = "../modules/lab-vpc"

  env           = local.env
  reg           = local.reg
  name          = "c"
  purpose       = "mtuLab"
  cidr_block    = local.cidr_c
  az_id         = var.az_id
  instance_type = var.instance_type
  allow_pmtud   = var.allow_pmtud
  test_file_mb  = var.test_file_mb

  allowed_ingress_cidrs = [local.cidr_a]
}
