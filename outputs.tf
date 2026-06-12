output "instance_public_ip" {
  description = "Public IP address of the EC2 lab instance."
  value       = aws_instance.monitoring_lab.public_ip
}

output "cloudwatch_agent_config_path" {
  description = "Path of the CloudWatch Agent config file on the EC2 instance."
  value       = "/opt/aws/amazon-cloudwatch-agent/bin/config.json"
}

output "key_pair_name" {
  description = "Generated EC2 Key Pair name."
  value       = aws_key_pair.lab_key.key_name
}

output "private_key_path" {
  description = "Local private key path used for SSH."
  value       = local_sensitive_file.private_key_pem.filename
}
