# ================================================================
# LOCALS
# ================================================================

locals {
  group_name = "SEIR_SSO_Users"
  policy_states = {
    report_only = "enabledForReportingButNotEnforced"
    enabled     = "enabled"
  }
}
