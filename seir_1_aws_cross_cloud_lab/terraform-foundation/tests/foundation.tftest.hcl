mock_provider "aws" {
  mock_data "aws_partition" {
    defaults = { partition = "aws" }
  }
}

variables {
  region             = "us-east-1"
  target_account_id  = "123456789012"
  availability_zones = ["us-east-1a", "us-east-1b"]
  public_key         = "ssh-rsa AAAAtest offline-fixture"
}

run "private_domain_network" {
  command = plan

  assert {
    condition = (
      aws_vpc.bank.enable_dns_support && aws_vpc.bank.enable_dns_hostnames &&
      aws_subnet.private["primary"].availability_zone != aws_subnet.private["secondary"].availability_zone &&
      alltrue([for s in aws_subnet.private : !s.map_public_ip_on_launch]) &&
      alltrue([for endpoint in aws_vpc_endpoint.service : endpoint.private_dns_enabled])
    )
    error_message = "The directory and domain-join endpoints need two private subnets and working VPC DNS."
  }

  assert {
    condition = (
      toset(keys(aws_vpc_endpoint.service)) == toset(["ssm", "ssmmessages", "ds"]) &&
      aws_vpc_endpoint.s3.vpc_endpoint_type == "Gateway" &&
      aws_iam_role.windows.name == "BalericaLegacyBankEC2Role" &&
      toset(keys(aws_iam_role_policy_attachment.ssm)) == toset(["AmazonSSMDirectoryServiceAccess", "AmazonSSMManagedInstanceCore"])
    )
    error_message = "Private domain join requires both management policies and the lab's private service endpoints."
  }
}

run "reject_same_az" {
  command = plan
  variables {
    availability_zones = ["us-east-1a", "us-east-1a"]
  }
  expect_failures = [var.availability_zones]
}

run "reject_private_key_input" {
  command = plan
  variables {
    public_key = "not-a-public-key"
  }
  expect_failures = [var.public_key]
}
