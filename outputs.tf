output "aws_account_id" {
  description = "Target AWS Account ID"
  value       = var.aws_account_id
}

output "aws_region" {
  description = "AWS Region"
  value       = var.region
}

output "mongo_vulnerable_public_ip" {
  description = "🔓 VULNERABLE: MongoDB EC2 public IP"
  value       = aws_eip.mongo_vulnerable.public_ip
}

output "mongo_vulnerable_ssh_command" {
  description = "🔓 VULNERABLE: SSH command to access instance"
  value       = "ssh -i ${aws_key_pair.mongo_vulnerable.key_name}.pem ec2-user@${aws_eip.mongo_vulnerable.public_ip}"
}

output "mongo_vulnerable_private_key_pem" {
  description = "SSH Private Key - SAVE SECURELY"
  value       = tls_private_key.mongo_vulnerable.private_key_pem
  sensitive   = true
}

output "mongo_vulnerable_instance_id" {
  description = "MongoDB EC2 Instance ID"
  value       = aws_instance.mongo_vulnerable.id
}

output "mongo_vulnerable_iam_role" {
  description = "🔓 VULNERABLE: IAM role ARN with full AWS access"
  value       = aws_iam_role.mongo_ec2_vulnerable.arn
}

output "mongo_vulnerable_security_group" {
  description = "🔓 VULNERABLE: Security group with SSH exposed"
  value       = aws_security_group.mongo_vulnerable.id
}

output "mongodb_connection_string" {
  description = "🔓 VULNERABLE: MongoDB public connection string"
  value       = "mongodb://${var.mongo_username}:${var.mongo_password}@${aws_eip.mongo_vulnerable.public_ip}:27017/admin"
  sensitive   = true
}
