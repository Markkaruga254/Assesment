# Task 3: AWS Cloud Infrastructure

## Overview

Deployed a Linux virtual machine on Amazon Web Services (AWS) and configured it to host a custom website using Nginx.

## Cloud Configuration

| Component | Configuration |
|---|---|
| Cloud provider | AWS |
| Region | US East (N. Virginia) — us-east-1 |
| Instance ID | i-07bc2fa425c23d1e6 |
| Instance type | t3.micro |
| Operating system | Amazon Linux 2023 |
| Storage | 8 GiB |
| Web server | Nginx |
| Static public IP | 107.21.121.128 |

## SSH Access

Created an EC2 key pair named `task3-ec2-key` for secure SSH access.

Connected to the instance using:

```bash
ssh -i ~/.ssh/task3-ec2-key.pem ec2-user@107.21.121.128
```

The private key was stored locally and protected with restricted file permissions.

## Network Security

Created a security group named `task3-web-sg` with these inbound rules:

| Service | Protocol | Port | Source |
|---|---|---|---|
| SSH | TCP | 22 | Administrator IP only |
| HTTP | TCP | 80 | 0.0.0.0/0 |

SSH access was restricted to the administrator's public IP address.

## Web Server Configuration

Configured EC2 User Data with a Bash script to:

- Install Nginx using DNF.
- Create a customized landing page.
- Enable Nginx at system startup.
- Start the Nginx service.

The landing page identifies the deployment as an AWS EC2 infrastructure deployment.

### User Data Troubleshooting

The initial cloud-init execution failed because of a leading blank line before the Bash shebang (`#!/bin/bash`).

Inspected the cloud-init logs, identified the execution error, and recovered by executing the stored user-data script explicitly through Bash:

```bash
sudo bash -x /var/lib/cloud/instance/user-data.txt
```

Verified that Nginx was installed and running.

## Static IP Configuration

Allocated an AWS Elastic IP address and associated it with the EC2 instance.

Static IP: `107.21.121.128`

## Deployment Verification

Verified the following:

- SSH connection to the EC2 instance succeeded.
- Nginx service reported `active (running)`.
- Local HTTP request returned `HTTP/1.1 200 OK`.
- The custom landing page was accessible through the public Elastic IP.

## Website

[http://107.21.121.128](http://107.21.121.128)

## Conclusion

Successfully provisioned an AWS Linux virtual machine, configured network security, installed and started Nginx, deployed a customized landing page, and associated a static public IP address.
