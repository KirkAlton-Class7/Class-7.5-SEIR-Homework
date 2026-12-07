# ================================================================
# WORKLOAD ACCOUNT AND NETWORK
# ================================================================

variable "target_account_id" {
  type        = string
  description = "AWS workload account that will own the lab VPC and EC2 role."

  validation {
    condition     = can(regex("^[0-9]{12}$", var.target_account_id))
    error_message = "Supply the 12-digit AWS workload account ID."
  }
}

variable "region" {
  type        = string
  description = "AWS region shared with the directory and Windows workload."
}

variable "availability_zones" {
  type        = tuple([string, string])
  description = "Two distinct standard availability zones in the workload region. EC2 uses the first."

  validation {
    condition = (
      length(toset(var.availability_zones)) == 2 &&
      alltrue([for az in var.availability_zones : can(regex("^${var.region}[a-z]$", az))])
    )
    error_message = "Choose two distinct regional availability zones such as us-east-1a and us-east-1b."
  }
}

variable "public_key" {
  type        = string
  description = "OpenSSH RSA public key used for Windows EC2 password retrieval. Retain the private counterpart locally."

  validation {
    condition     = can(regex("^ssh-rsa [A-Za-z0-9+/]+={0,2}([ \\t]+[^\\r\\n]+)?$", trimspace(var.public_key)))
    error_message = "Provide the contents of a single OpenSSH RSA .pub file."
  }
}
