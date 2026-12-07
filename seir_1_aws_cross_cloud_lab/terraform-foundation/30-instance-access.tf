# ================================================================
# WINDOWS INSTANCE ACCESS
# ================================================================

resource "aws_iam_role" "windows" {
  name = "BalericaLegacyBankEC2Role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  for_each = toset(["AmazonSSMManagedInstanceCore", "AmazonSSMDirectoryServiceAccess"])

  role       = aws_iam_role.windows.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/${each.key}"
}

resource "aws_iam_instance_profile" "windows" {
  name = "BalericaLegacyBankEC2Role"
  role = aws_iam_role.windows.name
}

resource "aws_key_pair" "windows" {
  key_name   = "${local.name_prefix}-windows"
  public_key = trimspace(var.public_key)
}
