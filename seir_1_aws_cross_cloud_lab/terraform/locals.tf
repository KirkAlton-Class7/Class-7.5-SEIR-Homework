# ================================================================
# SHARED LOCALS
# ================================================================

locals {
  common_tags = {
    Environment = "SEIR"
    Project     = "BalericaBank"
    Application = "BalericaLegacyBank"
  }

  # The control instance and its volume must fail the operator tag conditions.
  instance_tags = {
    app = merge(local.common_tags, {
      Name = "BALBANK-APP01"
    })
    control = merge(local.common_tags, {
      Name        = "NOT-BALERICA-TEST01"
      Project     = "OtherProject"
      Application = "ControlResource"
    })
  }
}
