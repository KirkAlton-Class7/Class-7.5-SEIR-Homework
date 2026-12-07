# ================================================================
# IAM IDENTITY CENTER
# ================================================================

resource "aws_ssoadmin_permission_set" "operator" {
  provider         = aws.identity
  count            = var.enable_operator ? 1 : 0
  name             = "BalericaBank-Operator"
  instance_arn     = one(data.aws_ssoadmin_instances.workforce[0].arns)
  session_duration = "PT1H"
}

resource "aws_ssoadmin_permission_set_inline_policy" "operator" {
  provider           = aws.identity
  count              = var.enable_operator ? 1 : 0
  instance_arn       = aws_ssoadmin_permission_set.operator[0].instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.operator[0].arn
  inline_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowEC2Discovery"
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeInstanceStatus",
          "ec2:DescribeTags",
          "ec2:DescribeVolumes",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeSubnets",
          "ec2:DescribeVpcs",
        ]
        Resource = "*"
      },
      {
        Sid      = "OperateBalericaBankInstances"
        Effect   = "Allow"
        Action   = ["ec2:StartInstances", "ec2:StopInstances", "ec2:RebootInstances"]
        Resource = "arn:aws:ec2:${var.region}:${var.target_account_id}:instance/*"
        Condition = {
          StringEquals = {
            "aws:ResourceTag/Project"     = local.common_tags.Project
            "aws:ResourceTag/Environment" = local.common_tags.Environment
          }
        }
      },
    ]
  })
}

resource "aws_ssoadmin_account_assignment" "operators" {
  provider           = aws.identity
  count              = var.enable_operator ? 1 : 0
  instance_arn       = aws_ssoadmin_permission_set.operator[0].instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.operator[0].arn
  principal_id       = data.aws_identitystore_group.operators[0].group_id
  principal_type     = "GROUP"
  target_id          = var.target_account_id
  target_type        = "AWS_ACCOUNT"

  depends_on = [aws_ssoadmin_permission_set_inline_policy.operator]
}
