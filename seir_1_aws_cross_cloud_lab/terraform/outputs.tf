# ================================================================
# TERRAFORM OUTPUTS
# ================================================================

output "directory_id" {
  description = "Managed Microsoft AD directory ID for Gate 1."
  value       = aws_directory_service_directory.bank.id
}

output "directory_dns" {
  description = "Directory DNS addresses used to verify the domain join."
  value       = aws_directory_service_directory.bank.dns_ip_addresses
}

output "instance_ids" {
  description = "EC2 instance IDs keyed by application and control role."
  value       = { for role, instance in aws_instance.windows : role => instance.id }
}
