# VPC and its private subnet

resource "aws_vpc" "this" {
  cidr_block           = var.cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name    = format(local.prefix, "vpc")
    Service = "vpc"
    Purpose = var.purpose
  }
}

resource "aws_subnet" "private" {
  vpc_id               = aws_vpc.this.id
  cidr_block           = cidrsubnet(var.cidr_block, 8, 1)
  availability_zone_id = var.az_id

  tags = {
    Name    = "${format(local.prefix, "subnet")}-private"
    Service = "subnet"
    Purpose = var.purpose
  }
}
