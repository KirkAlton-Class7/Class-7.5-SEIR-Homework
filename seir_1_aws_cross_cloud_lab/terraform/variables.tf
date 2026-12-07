# ================================================================
# TERRAFORM VARIABLES
# ================================================================

# ----------------------------------------------------------------
# AWS Provider and Account Inputs
# ----------------------------------------------------------------
variable "region" {
  description = "Region containing the existing Balerica VPC."
  type        = string
}

variable "target_account_id" {
  description = "Workload account receiving the operator assignment."
  type        = string
}

variable "identity_center_region" {
  description = "IAM Identity Center home region."
  type        = string
}

variable "identity_center_profile" {
  description = "Optional separate administrator CLI profile for the Identity Center organization instance."
  type        = string
  default     = null
}

# ----------------------------------------------------------------
# Directory and Workload Inputs
# ----------------------------------------------------------------
variable "vpc_id" {
  description = "Existing Balerica VPC with default tenancy."
  type        = string
}

variable "private_subnet_ids" {
  description = "Two private subnets in distinct availability zones. First subnet hosts the instances."
  type        = tuple([string, string])
}

variable "directory_password" {
  description = "Directory administrator password. Protect remote state."
  type        = string
  sensitive   = true
}

variable "instance_profile" {
  description = "Existing instance profile for BalericaLegacyBankEC2Role with both SSM policies from Gate 2."
  type        = string
}

variable "security_group_ids" {
  description = "Existing workload security groups permitting directory and SSM connectivity."
  type        = set(string)
}

variable "key_name" {
  description = "Existing EC2 key pair for Windows password retrieval."
  type        = string
}

# ----------------------------------------------------------------
# Workforce Access Inputs
# ----------------------------------------------------------------
variable "enable_operator" {
  description = "Enable after Gate 7 SCIM group synchronization."
  type        = bool
  default     = false
}
