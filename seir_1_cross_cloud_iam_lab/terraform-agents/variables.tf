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

variable "agents" {
  description = "Enable one identity per approved purpose. Revoke the grant independently of its federation."
  type = map(object({
    purpose = string
    grant   = optional(bool, false)
  }))
  default = {}
  validation {
    condition = alltrue([
      for key, agent in var.agents :
      (key == "r2d2" && agent.purpose == "arc_inventory") ||
      (key == "c3po" && agent.purpose == "document_reader")
    ])
    error_message = "Only r2d2/arc_inventory and c3po/document_reader are permitted."
  }
}

variable "enable_federation" {
  type        = bool
  default     = false
  description = "Enable only after verifying protected environments and reviewing the exact GitHub subject."
  validation {
    condition     = var.enable_federation || !anytrue([for agent in var.agents : agent.grant])
    error_message = "Review and enable federation before granting workload access."
  }
}

variable "trusted_repository" {
  type        = string
  default     = null
  description = "Approved GitHub owner/repository with protected per-agent environments."
  validation {
    condition     = !var.enable_federation || can(regex("^[A-Za-z0-9-]+(_[0-9]+)?/[A-Za-z0-9_.-]+$", var.trusted_repository))
    error_message = "Provide an exact GitHub owner/repository before enabling federation."
  }
}

variable "stage_fixture" {
  type        = bool
  default     = false
  description = "Temporarily allow the signed-in operator to create and verify probe.txt before federation."

  validation {
    condition     = !var.stage_fixture || (!var.enable_federation && contains(keys(var.agents), "c3po"))
    error_message = "Stage the fixture only with C-3PO present and federation disabled."
  }
}

variable "stage_inventory" {
  type        = bool
  default     = false
  description = "Temporarily allow the signed-in operator to create and verify inventory.json before federation."

  validation {
    condition     = !var.stage_inventory || (!var.stage_fixture && !var.enable_federation && contains(keys(var.agents), "r2d2"))
    error_message = "Stage only the inventory fixture with R2-D2 present, document staging off and federation disabled."
  }
}
