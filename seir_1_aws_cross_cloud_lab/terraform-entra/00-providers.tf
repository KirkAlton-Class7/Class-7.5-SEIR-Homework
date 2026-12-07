# ================================================================
# MICROSOFT ENTRA ID
# ================================================================

terraform {
  required_version = ">= 1.11"

  required_providers {
    msgraph = {
      source  = "Microsoft/msgraph"
      version = "~> 0.6.0"
    }

    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
    }
  }
}

provider "azuread" {
  tenant_id = var.tenant_id
}

provider "msgraph" {
  tenant_id = var.tenant_id
}
