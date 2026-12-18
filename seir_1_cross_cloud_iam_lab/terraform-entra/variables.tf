# ================================================================
# VARIABLES
# ================================================================

variable "tenant_id" {
  type        = string
  description = "Lab Entra tenant ID."
}

variable "subscription_id" {
  type        = string
  description = "Subscription containing SEIR-ARC-RG."
}

variable "lab_users" {
  description = "New pilot users keyed by stable operator name. Membership controls RDP independently of MFA."
  type = map(object({
    username       = string
    given_name     = string
    surname        = string
    rdp_member     = optional(bool, true)
    usage_location = optional(string)
    assign_p2      = optional(bool, false)
  }))
  validation {
    condition = length(var.lab_users) > 0 && length(distinct([for user in var.lab_users : lower(user.username)])) == length(var.lab_users) && alltrue([
      for user in var.lab_users : can(regex("^[a-z][a-z0-9_-]{1,39}$", user.username)) && !contains(["chewbacca", "scimtest"], user.username)
    ])
    error_message = "Use unique lowercase pilot aliases and reserve the Phase 1 accounts."
  }
  validation {
    condition     = alltrue([for user in var.lab_users : !user.assign_p2 || can(regex("^[A-Z]{2}$", user.usage_location))])
    error_message = "Set a two-letter uppercase usage location before assigning a P2 license."
  }
}

variable "initial_passwords" {
  description = "Bootstrap secrets by user key, supplied from Keychain."
  type        = map(string)
  sensitive   = true
  nullable    = false
  validation {
    condition     = alltrue([for key in keys(var.lab_users) : try(length(var.initial_passwords[key]) >= 16, false)])
    error_message = "Supply a bootstrap password of at least 16 characters for each pilot."
  }
}

variable "mfa_mode" {
  type        = string
  default     = "disabled"
  description = "Only create the scoped policy after confirming licensing and tenant compatibility."
  validation {
    condition     = contains(["disabled", "report_only", "enabled"], var.mfa_mode)
    error_message = "Choose disabled, report_only or enabled."
  }
}

variable "enable_login" {
  type        = bool
  default     = false
  description = "Grant standard login after MFA enforcement has been verified."
  validation {
    condition     = !var.enable_login || var.mfa_mode == "enabled"
    error_message = "Enforce MFA before granting login."
  }
}
