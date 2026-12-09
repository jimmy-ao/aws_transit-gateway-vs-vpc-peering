locals {
  # Short codes used in names: <env>-<type>-<region>-<descriptor>
  env_codes = {
    lab     = "l"
    dev     = "d"
    staging = "s"
    prod    = "p"
  }

  region_codes = {
    "eu-north-1"   = "eun1"
    "eu-west-1"    = "euw1"
    "eu-west-3"    = "euw3"
    "eu-central-1" = "euc1"
    "us-east-1"    = "use1"
    "us-west-2"    = "usw2"
  }

  env = local.env_codes[var.environment]
  reg = local.region_codes[var.region]

  # A: client. B: reached over peering. C: reached over Transit Gateway.
  cidr_a = "10.10.0.0/16"
  cidr_b = "10.20.0.0/16"
  cidr_c = "10.30.0.0/16"
}
