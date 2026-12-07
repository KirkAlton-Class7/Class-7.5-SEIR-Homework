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
  region              = var.region
  allowed_account_ids = [var.target_account_id]

  default_tags {
    tags = local.common_tags
  }
}
