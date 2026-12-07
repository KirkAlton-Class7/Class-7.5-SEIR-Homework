# ================================================================
# WORKLOAD HANDOFF
# ================================================================

output "workload_tfvars" {
  description = "Non-secret input object for the adjacent terraform root. The first subnet hosts the two Windows instances."
  value = {
    region             = var.region
    target_account_id  = var.target_account_id
    vpc_id             = aws_vpc.bank.id
    private_subnet_ids = [aws_subnet.private["primary"].id, aws_subnet.private["secondary"].id]
    security_group_ids = [aws_security_group.windows.id]
    instance_profile   = aws_iam_instance_profile.windows.name
    key_name           = aws_key_pair.windows.key_name
  }
}
