# ================================================================
# SYSTEMS MANAGER DOMAIN JOIN
# ================================================================

# Join using the EC2 instance role. The directory administrator password stays out of SSM.
resource "aws_ssm_document" "domain_join" {
  name          = "BalericaBank-JoinDirectory"
  document_type = "Command"
  content = jsonencode({
    schemaVersion = "2.2"
    description   = "Join the application server to Managed Microsoft AD"
    mainSteps = [{
      action = "aws:domainJoin"
      name   = "joinDirectory"
      inputs = {
        directoryId    = aws_directory_service_directory.bank.id
        directoryName  = aws_directory_service_directory.bank.name
        dnsIpAddresses = sort(aws_directory_service_directory.bank.dns_ip_addresses)
      }
    }]
  })
}

resource "aws_ssm_association" "domain_join" {
  name = aws_ssm_document.domain_join.name

  targets {
    key    = "InstanceIds"
    values = [aws_instance.windows["app"].id]
  }
}
