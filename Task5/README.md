cat > README.md <<'EOF'
# Task 5 - Infrastructure as Code with Terraform

## Overview

This task provisions AWS infrastructure using Terraform. It creates a VPC, public subnet, internet gateway, route table, security group, and an EC2 web server.

## Infrastructure

| Resource | Configuration |
|---|---|
| Cloud provider | AWS |
| Region | us-east-1 |
| VPC | 10.20.0.0/16 |
| Public subnet | 10.20.1.0/24 |
| Availability zone | us-east-1a |
| Internet gateway | Attached to the Task 5 VPC |
| Route table | Default route to internet gateway |
| EC2 instance | t3.micro |
| Operating system | Amazon Linux 2023 |
| Web server | Nginx |
| Storage | 8 GiB encrypted gp3 |
| SSH key pair | task3-ec2-key |

## Security

The EC2 security group allows:
- SSH (TCP 22) only from the administrator IP range `102.135.168.147/32`.
- HTTP (TCP 80) from the internet.

Outbound traffic is allowed.

## Terraform files

- `main.tf` - Provider configuration, data sources, and AWS resources.
- `variables.tf` - Configurable region, key pair, and SSH source CIDR.
- `outputs.tf` - Instance, network, security group, and website outputs.
- `.terraform.lock.hcl` - Locks the selected Terraform provider version.

Terraform state, plans, local provider files, and variable files are excluded from version control.

## Deployment

Authenticate with the AWS CLI. For this environment, temporary credentials from the AWS CLI browser login were exported into the current shell:

```bash
aws login --region us-east-1
eval "$(aws configure export-credentials --format env)"
export AWS_DEFAULT_REGION=us-east-1
export AWS_REGION=us-east-1
