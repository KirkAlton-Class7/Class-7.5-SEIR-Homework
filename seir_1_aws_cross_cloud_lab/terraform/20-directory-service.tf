# ================================================================
# AWS MANAGED MICROSOFT AD
# ================================================================

resource "aws_directory_service_directory" "bank" {
  name       = "corp.balericabank.com"
  short_name = "BALBANK"
  type       = "MicrosoftAD"
  edition    = "Standard"
  password   = var.directory_password

  vpc_settings {
    vpc_id     = var.vpc_id
    subnet_ids = var.private_subnet_ids
  }

  tags = local.common_tags

  lifecycle {
    precondition {
      condition     = data.aws_caller_identity.workload.account_id == var.target_account_id
      error_message = "The workload provider must use the intended target account."
    }
    precondition {
      condition = (
        data.aws_vpc.bank.instance_tenancy == "default" &&
        alltrue([for subnet in data.aws_subnet.directory : subnet.vpc_id == var.vpc_id]) &&
        length(toset([for subnet in data.aws_subnet.directory : subnet.availability_zone])) == 2
      )
      error_message = "Select a default-tenancy VPC and two of its subnets in different zones."
    }
  }
}
