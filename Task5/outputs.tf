output "instance_id" {
  description = "Terraform-managed EC2 instance ID"
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.web.public_ip
}

output "website_url" {
  description = "URL of the Nginx landing page"
  value       = "http://${aws_instance.web.public_ip}"
}

output "vpc_id" {
  description = "Task 5 VPC ID"
  value       = aws_vpc.task5.id
}

output "subnet_id" {
  description = "Task 5 public subnet ID"
  value       = aws_subnet.public.id
}

output "security_group_id" {
  description = "Task 5 security group ID"
  value       = aws_security_group.web.id
}
