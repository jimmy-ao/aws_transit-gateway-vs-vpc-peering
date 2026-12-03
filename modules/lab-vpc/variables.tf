variable "env" {
  description = "Short environment code used in names (e.g. l for lab)"
  type        = string
}

variable "reg" {
  description = "Short region code used in names (e.g. eun1 for eu-north-1)"
  type        = string
}

variable "name" {
  description = "Short descriptor for this VPC, used in names (e.g. a, b, c)"
  type        = string
}

variable "purpose" {
  description = "Value of the Purpose tag on every resource in this VPC"
  type        = string
}

variable "cidr_block" {
  description = "IPv4 CIDR of the VPC. Must not overlap with any peer."
  type        = string
}

variable "az_id" {
  description = "Availability Zone ID (e.g. eun1-az1), not the AZ name"
  type        = string
}

variable "instance_type" {
  description = "Test instance type"
  type        = string
  default     = "t3.micro"
}

variable "create_eice" {
  description = "Create an EC2 Instance Connect Endpoint in this VPC"
  type        = bool
  default     = false
}

variable "allowed_ingress_cidrs" {
  description = "CIDRs allowed to reach the test instance (all protocols)"
  type        = list(string)
  default     = []
}

variable "eice_extra_ssh_cidrs" {
  description = "Extra CIDRs (e.g. peered VPCs) the endpoint may SSH into"
  type        = list(string)
  default     = []
}

variable "allow_pmtud" {
  description = "Allow inbound ICMP 'fragmentation needed' (type 3, code 4) so Path MTU Discovery works"
  type        = bool
  default     = false
}

variable "test_file_mb" {
  description = "Size in MB of a random test file served at /big.bin (0 = no file)"
  type        = number
  default     = 0
}
