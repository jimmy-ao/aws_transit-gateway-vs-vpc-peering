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
  description = "AZ ID shared by every lab subnet and attachment"
  type        = string
  default     = "eun1-az1"
}

variable "instance_type" {
  description = "Test instance type"
  type        = string
  default     = "t3.micro"
}

variable "isolate_spokes" {
  description = "Segmentation demo: spokes A and C can reach shared VPC B, but not each other"
  type        = bool
  default     = false
}
