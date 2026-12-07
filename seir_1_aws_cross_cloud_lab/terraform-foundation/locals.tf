# ================================================================
# FOUNDATION LOCALS
# ================================================================

locals {
  name_prefix = "balerica-bank"
  vpc_cidr    = "10.75.0.0/16"

  common_tags = {
    Application = "BalericaLegacyBank"
    Environment = "SEIR"
    Project     = "BalericaBank"
    ManagedBy   = "Terraform"
  }

  private_subnets = {
    primary   = { az = var.availability_zones[0], cidr = cidrsubnet(local.vpc_cidr, 8, 10) }
    secondary = { az = var.availability_zones[1], cidr = cidrsubnet(local.vpc_cidr, 8, 20) }
  }
}
