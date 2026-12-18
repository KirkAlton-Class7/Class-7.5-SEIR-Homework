# ================================================================
# VARIABLES
# ================================================================

# ----------------------------------------------------------------
# Google Cloud and RDP Inputs
# ----------------------------------------------------------------
variable "project_id" {
  type        = string
  description = "GCP project hosting the Windows VM."
}

variable "zone" {
  type        = string
  default     = "us-central1-a"
  description = "Zone in the subnet region."
}

variable "network" {
  type        = string
  default     = "default"
  description = "Existing VPC network name."
}

variable "subnetwork" {
  type        = string
  description = "Existing subnet in the selected network and zone's region."
}

variable "enable_windows_rdp_test_client" {
  type        = bool
  default     = false
  description = "Provision a temporary Windows client for Entra-authenticated RDP testing against the GCP Windows server."
}

variable "workstation_cidr" {
  type        = string
  description = "Public IPv4 address of the RDP client in /32 notation."

  validation {
    condition     = can(cidrnetmask(var.workstation_cidr)) && endswith(var.workstation_cidr, "/32")
    error_message = "Supply one IPv4 client address with a /32 prefix."
  }
}

# ----------------------------------------------------------------
# Azure Arc Inputs
# ----------------------------------------------------------------
variable "subscription_id" {
  type        = string
  description = "Azure subscription used by the Arc lab."
}

variable "azure_location" {
  type        = string
  default     = "eastus"
  description = "Azure Arc region."
}
