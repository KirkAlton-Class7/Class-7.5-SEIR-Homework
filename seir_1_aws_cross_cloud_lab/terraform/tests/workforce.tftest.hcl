mock_provider "aws" {}
mock_provider "aws" {
  alias = "identity"
}
variables {
  region                 = "us-west-2"
  identity_center_region = "us-east-1"
  target_account_id      = "123456789012"
  vpc_id                 = "vpc-0123456789abcdef0"
  private_subnet_ids     = ["subnet-00000000000000001", "subnet-00000000000000002"]
  instance_profile       = "lab-profile"
  security_group_ids     = ["sg-0123456789abcdef0"]
  key_name               = "lab-key"
  directory_password     = "MockOnly-ForTesting123!"
}
override_data {
  target = data.aws_caller_identity.workload
  values = { account_id = "123456789012" }
}
override_data {
  target = data.aws_vpc.bank
  values = { instance_tenancy = "default" }
}
override_data {
  target = data.aws_subnet.directory["subnet-00000000000000001"]
  values = { availability_zone = "us-west-2a", vpc_id = "vpc-0123456789abcdef0" }
}
override_data {
  target = data.aws_subnet.directory["subnet-00000000000000002"]
  values = { availability_zone = "us-west-2b", vpc_id = "vpc-0123456789abcdef0" }
}
override_data {
  target = data.aws_ssm_parameter.windows
  values = { value = "ami-0123456789abcdef0" }
}
run "foundation" {
  command = plan
  assert {
    condition     = aws_instance.windows["control"].tags.Project == "OtherProject" && length(aws_ssoadmin_account_assignment.operators) == 0
    error_message = "Control instance and pre-SCIM access must remain separate."
  }
}
run "operator" {
  command = plan
  variables {
    enable_operator = true
  }
  override_data {
    target = data.aws_ssoadmin_instances.workforce[0]
    values = { arns = ["arn:aws:sso:::instance/ssoins-0123456789abcdef"], identity_store_ids = ["d-1234567890"] }
  }
  override_data {
    target = data.aws_identitystore_group.operators[0]
    values = { group_id = "11111111-1111-4111-8111-111111111111" }
  }
  assert {
    condition     = jsondecode(aws_ssoadmin_permission_set_inline_policy.operator[0].inline_policy).Statement[1].Condition.StringEquals["aws:ResourceTag/Project"] == aws_instance.windows["app"].tags.Project
    error_message = "The operator policy must match the application project tag."
  }
}
