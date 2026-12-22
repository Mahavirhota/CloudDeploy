output "vpc_id" {
  description = "VPC identifier"
  value       = aws_vpc.main.id
}

output "app_server_public_ip" {
  description = "Public IP address of the EC2 host"
  value       = aws_instance.app_server.public_ip
}

output "app_server_public_dns" {
  description = "Public DNS name of the EC2 host"
  value       = aws_instance.app_server.public_dns
}

output "ecr_repository_url" {
  description = "Amazon ECR repository URL for the backend container image"
  value       = module.ecr.repository_url
}
