# ================================================================
# PRIVATE SYSTEMS MANAGER AND DOMAIN JOIN
# ================================================================

resource "aws_security_group" "windows" {
  name        = "${local.name_prefix}-windows"
  description = "Private Windows instances managed through Systems Manager"
  vpc_id      = aws_vpc.bank.id
}

resource "aws_security_group" "endpoints" {
  name        = "${local.name_prefix}-endpoints"
  description = "Private HTTPS service access for lab Windows hosts"
  vpc_id      = aws_vpc.bank.id
}

resource "aws_vpc_security_group_ingress_rule" "endpoint_https" {
  security_group_id            = aws_security_group.endpoints.id
  referenced_security_group_id = aws_security_group.windows.id
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}

# Windows domain join needs AD DNS, Kerberos, LDAP, SMB and dynamic RPC inside this isolated VPC.
resource "aws_vpc_security_group_egress_rule" "windows_vpc" {
  security_group_id = aws_security_group.windows.id
  cidr_ipv4         = aws_vpc.bank.cidr_block
  ip_protocol       = "-1"
}

resource "aws_vpc_endpoint" "service" {
  for_each = toset(["ssm", "ssmmessages", "ds"])

  vpc_id              = aws_vpc.bank.id
  service_name        = "com.amazonaws.${var.region}.${each.key}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [for s in aws_subnet.private : s.id]
  security_group_ids  = [aws_security_group.endpoints.id]
  private_dns_enabled = true

  tags = { Name = "${local.name_prefix}-${each.key}" }
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.bank.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]

  tags = { Name = "${local.name_prefix}-s3" }
}

resource "aws_vpc_security_group_egress_rule" "windows_s3" {
  security_group_id = aws_security_group.windows.id
  prefix_list_id    = aws_vpc_endpoint.s3.prefix_list_id
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}
