# ================================================================
# EC2 WINDOWS INSTANCES
# ================================================================

resource "aws_instance" "windows" {
  for_each                    = local.instance_tags
  ami                         = data.aws_ssm_parameter.windows.value
  instance_type               = "t3.medium"
  subnet_id                   = var.private_subnet_ids[0]
  vpc_security_group_ids      = var.security_group_ids
  associate_public_ip_address = false
  key_name                    = var.key_name
  iam_instance_profile        = each.key == "app" ? var.instance_profile : null

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
    tags      = each.value
  }

  tags = each.value

  lifecycle {
    ignore_changes = [ami]
  }
}
