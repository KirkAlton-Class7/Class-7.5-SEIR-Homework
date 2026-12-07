# ================================================================
# HELPER DATA SOURCES
# ================================================================

# ----------------------------------------------------------------
# Workload Account, Network and Windows Image
# ----------------------------------------------------------------
data "aws_caller_identity" "workload" {}

data "aws_vpc" "bank" {
  id = var.vpc_id
}

data "aws_subnet" "directory" {
  for_each = toset(var.private_subnet_ids)
  id       = each.value
}

data "aws_ssm_parameter" "windows" {
  name = "/aws/service/ami-windows-latest/Windows_Server-2025-English-Full-Base"
}

# ----------------------------------------------------------------
# Provisioned Workforce Group
# ----------------------------------------------------------------
data "aws_ssoadmin_instances" "workforce" {
  provider = aws.identity
  count    = var.enable_operator ? 1 : 0
}

data "aws_identitystore_group" "operators" {
  provider          = aws.identity
  count             = var.enable_operator ? 1 : 0
  identity_store_id = one(data.aws_ssoadmin_instances.workforce[0].identity_store_ids)

  alternate_identifier {
    unique_attribute {
      attribute_path  = "DisplayName"
      attribute_value = "AWS_Balerica_Operators"
    }
  }
}
