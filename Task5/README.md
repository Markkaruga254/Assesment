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
```

From the Task 5 directory, initialize Terraform, validate the configuration, review the proposed changes, and apply them:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Review the plan before applying it. Terraform created the seven expected resources, with no changes or destructions reported in the initial apply.

## Verification

After deployment, inspect the outputs and verify that the web server responds:

```bash
terraform output
curl -I http://44.211.85.109
```

The HTTP request returned a successful response. I also connected to the instance over SSH using the restricted source IP rule and confirmed that Nginx was active. A subsequent Terraform plan reported no additional changes, confirming that the deployed infrastructure matched the configuration.

## Challenges and decisions

The main objective was to express the network and compute dependencies declaratively and keep remote access restricted. SSH was limited to the administrator's `/32` CIDR rather than opened to all addresses. I reviewed the Terraform plan before applying it and checked the resulting AWS resources and application response after deployment.

## Cleanup

When the infrastructure is no longer needed, it can be removed from this directory with:

```bash
terraform destroy
```

Review the destroy plan carefully before confirming. This removes the resources managed by this Terraform configuration.

## AI assistance

I used ChatGPT to help reason through the Terraform resource configuration, dependencies, security-group rules and deployment workflow. I checked the Terraform formatting and validation, reviewed the plan, applied the configuration, and verified the resulting instance and web server.
