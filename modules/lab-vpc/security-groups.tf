# Security groups, their rules, and the EC2 Instance Connect Endpoint

resource "aws_security_group" "instance" {
  name        = "${format(local.prefix, "sg")}-instance"
  description = "Lab test instance"
  vpc_id      = aws_vpc.this.id

  tags = {
    Name    = "${format(local.prefix, "sg")}-instance"
    Service = "securityGroup"
    Purpose = var.purpose
  }
}

resource "aws_vpc_security_group_egress_rule" "instance_all" {
  security_group_id = aws_security_group.instance.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
  description       = "Allow all outbound (there is no internet path anyway)"

  tags = {
    Name    = "${format(local.prefix, "sgr")}-instance-egress-all"
    Service = "securityGroupRule"
    Purpose = var.purpose
  }
}

# Peers are allowed in by CIDR from the root module (see peering/main.tf).
resource "aws_vpc_security_group_ingress_rule" "from_cidrs" {
  for_each = toset(var.allowed_ingress_cidrs)

  security_group_id = aws_security_group.instance.id
  ip_protocol       = "-1"
  cidr_ipv4         = each.value
  description       = "Lab traffic from ${each.value}"

  tags = {
    Name    = "${format(local.prefix, "sgr")}-instance-from-${replace(each.value, "/", "-")}"
    Service = "securityGroupRule"
    Purpose = var.purpose
  }
}

# --- EC2 Instance Connect Endpoint (optional, no hourly charge) ---------------

resource "aws_security_group" "eice" {
  count = var.create_eice ? 1 : 0

  name        = "${format(local.prefix, "sg")}-eice"
  description = "EC2 Instance Connect Endpoint"
  vpc_id      = aws_vpc.this.id

  tags = {
    Name    = "${format(local.prefix, "sg")}-eice"
    Service = "securityGroup"
    Purpose = var.purpose
  }
}

resource "aws_vpc_security_group_egress_rule" "eice_ssh" {
  count = var.create_eice ? 1 : 0

  security_group_id            = aws_security_group.eice[0].id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
  referenced_security_group_id = aws_security_group.instance.id
  description                  = "SSH to the lab instance"

  tags = {
    Name    = "${format(local.prefix, "sgr")}-eice-ssh-instance"
    Service = "securityGroupRule"
    Purpose = var.purpose
  }
}

# Optional: let the endpoint reach instances in peered VPCs too.
resource "aws_vpc_security_group_egress_rule" "eice_ssh_peers" {
  for_each = var.create_eice ? toset(var.eice_extra_ssh_cidrs) : toset([])

  security_group_id = aws_security_group.eice[0].id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = each.value
  description       = "SSH to peered VPC ${each.value}"

  tags = {
    Name    = "${format(local.prefix, "sgr")}-eice-ssh-${replace(each.value, "/", "-")}"
    Service = "securityGroupRule"
    Purpose = var.purpose
  }
}

resource "aws_vpc_security_group_ingress_rule" "instance_ssh_from_eice" {
  count = var.create_eice ? 1 : 0

  security_group_id            = aws_security_group.instance.id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
  referenced_security_group_id = aws_security_group.eice[0].id
  description                  = "SSH from EC2 Instance Connect Endpoint"

  tags = {
    Name    = "${format(local.prefix, "sgr")}-instance-ssh-from-eice"
    Service = "securityGroupRule"
    Purpose = var.purpose
  }
}

# Path MTU Discovery: let "fragmentation needed" messages back in.
# Security groups don't allow them by default, even for replies to your own traffic.
resource "aws_vpc_security_group_ingress_rule" "pmtud" {
  count = var.allow_pmtud ? 1 : 0

  security_group_id = aws_security_group.instance.id
  ip_protocol       = "icmp"
  from_port         = 3 # type: destination unreachable
  to_port           = 4 # code: fragmentation needed and DF set
  cidr_ipv4         = "0.0.0.0/0"
  description       = "ICMP fragmentation needed (PMTUD)"

  tags = {
    Name    = "${format(local.prefix, "sgr")}-instance-pmtud"
    Service = "securityGroupRule"
    Purpose = var.purpose
  }
}

resource "aws_ec2_instance_connect_endpoint" "this" {
  count = var.create_eice ? 1 : 0

  subnet_id          = aws_subnet.private.id
  security_group_ids = [aws_security_group.eice[0].id]
  preserve_client_ip = false

  tags = {
    Name    = format(local.prefix, "eice")
    Service = "instanceConnectEndpoint"
    Purpose = var.purpose
  }
}
