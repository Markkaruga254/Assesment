# Task 6 – AWS CI/CD Integration

## Overview

This task implements a GitHub Actions CI/CD pipeline that tests and deploys
the Flask Notes application to the AWS EC2 instance created in Task 3.

The pipeline is triggered by pushes to `main` or manually through
GitHub Actions.

## Deployment architecture

1. GitHub Actions checks out the repository.
2. Python dependencies are installed and the Task 1 pytest suite runs.
3. The application and deployment script are packaged into a ZIP artifact.
4. GitHub Actions authenticates to AWS using OpenID Connect (OIDC) and an
   IAM role, avoiding long-lived AWS access keys in GitHub.
5. The artifact is uploaded to the private Task 4 S3 bucket under
   `task6-artifacts/`.
6. AWS Systems Manager (SSM) sends the deployment command to the Task 3 EC2
   instance.
7. EC2 downloads the artifact, creates a versioned release, installs its
   Python dependencies, and runs the application using Gunicorn and systemd.
8. Nginx reverse-proxies HTTP traffic to the application.
9. The workflow checks the public `/health` endpoint.

## AWS services

- **EC2:** Hosts the Flask application.
- **S3:** Stores versioned deployment artifacts in the Task 4 bucket.
- **IAM OIDC:** Grants GitHub Actions temporary AWS credentials.
- **Systems Manager:** Executes deployment commands on EC2 without SSH keys.

The GitHub Actions role is restricted to the repository's `main` branch.
Its permissions are limited to uploading Task 6 artifacts and deploying to
the designated EC2 instance.

The EC2 instance role has read access to the Task 6 artifact prefix.

## Application runtime

- Gunicorn listens on `127.0.0.1:8000`.
- Nginx accepts public HTTP traffic on port 80.
- systemd manages the `assessment-notes` service.
- SQLite data is stored at `/var/lib/assessment-notes/notes.db`, outside
  versioned release directories.
- The original Task 3 Nginx landing page is backed up before the proxy
  configuration is installed.

## Deployment and rollback

Each artifact is identified by its Git commit SHA. Releases are stored
under `/opt/assessment-notes/releases/`.

The deployment script checks application health before completing the
Nginx configuration. If application startup or the health check fails,
it attempts to restore the previous release. On the first deployment,
it removes the new application proxy configuration if deployment fails.

## Verification

After deployment, verify:

- The GitHub Actions workflow completes successfully.
- The S3 artifact exists under `task6-artifacts/`.
- The SSM deployment command succeeds.
- The public `http://107.21.121.128/health` endpoint returns a healthy
  response.
- The application can create and retrieve notes.

## Files

- `.github/workflows/task6-deploy.yml` – CI/CD workflow.
- `Task6/iam/` – IAM trust and permissions policy documents.
- `Task6/scripts/deploy.sh` – EC2 deployment and rollback script.

No AWS access keys, private keys, Terraform state, or local database files
are included in the deployment artifact.
