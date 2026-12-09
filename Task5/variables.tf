variable "aws_region" {
  description = "AWS region for Task 5 resources"
  type        = string
  default     = "us-east-1"
}

variable "key_pair_name" {
  description = "Existing AWS EC2 key pair"
  type        = string
  default     = "task3-ec2-key"
}

variable "ssh_allowed_cidr" {
  description = "Administrator public IP allowed to SSH into the instance"
  type        = string
  default     = "102.135.168.147/32"
}
