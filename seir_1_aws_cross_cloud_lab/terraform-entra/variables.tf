# ================================================================
# INPUTS
# ================================================================

variable "tenant_id" {
  type        = string
  description = "Verified lab Entra tenant ID. This root has no Azure subscription resources."
}

variable "gate" {
  type        = number
  default     = 4
  description = "Highest gate entered. Gate 7 adds the workforce groups; 8 removes the verified direct grant; 12 removes operator membership."

  validation {
    condition     = contains(range(4, 13), var.gate)
    error_message = "Choose an integer gate from 4 through 12."
  }
}

variable "operator_upn" {
  type        = string
  default     = "chewbacca@kirkdevsecops.com"
  description = "UPN of the Terraform-managed member for operator login and revocation tests."
}

variable "scim_probe_upn" {
  type        = string
  default     = "scimtest@kirkdevsecops.com"
  description = "UPN of the Terraform-managed member for the Gate 6 SCIM pilot."
  validation {
    condition     = lower(var.scim_probe_upn) != lower(var.operator_upn)
    error_message = "Use a different member for the SCIM pilot and operator."
  }
}

variable "operator_initial_password" {
  type        = string
  sensitive   = true
  nullable    = false
  description = "Temporary password for creation of the operator. Supply from the lab secret store."

  validation {
    condition     = length(var.operator_initial_password) >= 8 && length(var.operator_initial_password) <= 256
    error_message = "Supply an operator password of 8 to 256 characters that meets the tenant policy."
  }
}

variable "scim_probe_initial_password" {
  type        = string
  sensitive   = true
  nullable    = false
  description = "Temporary password for creation of the SCIM pilot. Supply from the lab secret store."

  validation {
    condition     = length(var.scim_probe_initial_password) >= 8 && length(var.scim_probe_initial_password) <= 256 && var.scim_probe_initial_password != var.operator_initial_password
    error_message = "Supply a distinct SCIM pilot password of 8 to 256 characters that meets the tenant policy."
  }
}

variable "app_role_id" {
  type        = string
  default     = null
  description = "Optional user-assignable app role ID to override the gallery role named User."
}

variable "saml" {
  type = object({
    entity_id  = string
    reply_urls = set(string)
  })
  default     = null
  description = "AWS SP entity ID and complete set of trusted Web reply URLs, including the ACS. Supply from Gate 5 onward."

  validation {
    condition     = var.gate < 5 || try(length(trimspace(var.saml.entity_id)) > 0 && length(var.saml.reply_urls) > 0 && alltrue([for uri in var.saml.reply_urls : startswith(uri, "https://")]), false)
    error_message = "At Gate 5 and later, supply the exact AWS entity ID and at least one HTTPS reply URL."
  }
}

variable "scim_template_id" {
  type        = string
  default     = null
  description = "ID from the enterprise app's synchronization template list. Set to manage a provisioning job after installing the endpoint and token."
}

variable "prestage_groups" {
  type        = bool
  default     = false
  description = "Manage the four empty/reused lab groups before their gates. Assignments and memberships still follow gate."
}

variable "scim_credentials" {
  type = object({
    endpoint = string
    revision = number
  })
  default     = null
  description = "Opt in to installing the AWS SCIM endpoint and ephemeral token. Increment revision for each rotation."
  validation {
    condition = var.scim_credentials == null || try(
      var.gate >= 6 &&
      can(regex("^https://scim[.][a-z0-9-]+[.]amazonaws[.]com/[^?#]+/scim/v2/?$", var.scim_credentials.endpoint)) &&
      var.scim_credentials.revision >= 1 && var.scim_credentials.revision == floor(var.scim_credentials.revision),
      false
    )
    error_message = "At Gate 6 or later, use the AWS-provided commercial SCIM endpoint and a positive integer revision."
  }
}

variable "scim_token" {
  type        = string
  sensitive   = true
  ephemeral   = true
  default     = null
  description = "AWS-issued SCIM access token supplied through TF_VAR_scim_token when installing or rotating credentials."
}
