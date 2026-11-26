variable "region" {
  description = "AWS Region for the lab"
  type        = string
  default     = "eu-north-1"
}

variable "environment" {
  description = "Environment name; its short code is used in resource names"
  type        = string
  default     = "lab"

  validation {
    condition     = contains(["lab", "dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: lab, dev, staging, prod."
  }
}

variable "project" {
  description = "Project name, used in the Project default tag"
  type        = string
  default     = "tgw-vs-peering"
}

variable "az_id" {
  description = "AZ ID shared by every lab subnet, so peering traffic stays in one AZ (free)"
  type        = string
  default     = "eun1-az1"
}

variable "instance_type" {
  description = "Test instance type"
  type        = string
  default     = "t3.micro"
}

variable "transitivity_demo" {
  description = "Add VPC C, peered with B only, to prove peering is not transitive"
  type        = bool
  default     = true
}
