# ================================================================
# TERRAFORM PROVIDERS
# ================================================================

terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.46.0"
    }
  }
}

provider "aws" {
  region = var.region
}

provider "aws" {
  alias   = "identity"
  profile = var.identity_center_profile
  region  = var.identity_center_region
}
