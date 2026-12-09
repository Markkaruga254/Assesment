# DevOps Engineer Technical Assessment

This repository contains my implementation and documentation for Tasks 1–7 of the DevOps Engineer technical assessment.

## Tasks

| Task | Focus | Documentation |
|---|---|---|
| 1 | Flask notes application and automated tests | [Task 1 README](Task1/README.md) |
| 2 | Docker containerization | [Task 2 README](Task2/README.md) |
| 3 | AWS EC2 deployment and Nginx | [Task 3 README](Task3/README.md) |
| 4 | Private and encrypted Amazon S3 storage | [Task 4 README](Task4/README.md) |
| 5 | AWS infrastructure provisioned with Terraform | [Task 5 README](Task5/README.md) |
| 6 | GitHub Actions CI/CD with OIDC and SSM | [Task 6 README](Task6/README.md) |
| 7 | Prometheus, Grafana, Blackbox monitoring and alerting | [Task 7 README](Task7/README.md) |

Each task directory contains its implementation and task-specific notes, including the approach, verification and relevant challenges.

## Additional notes

- Tasks 1–7 were implemented and documented. The Task 7 monitoring and alerting evidence is in [Task7/screenshots](Task7/screenshots/).
- The implementations were tested using the relevant tools for each task: application tests, Docker health checks, AWS CLI verification, Terraform plans and deployment checks, GitHub Actions, and monitoring/alert validation. Individual README files describe the checks performed.
- AWS resources were deployed in `us-east-1`. Review the task documentation for resource configuration and access restrictions.
- The bonus virtualization/hypervisor task was intentionally not attempted. I chose to submit work I could explain and defend rather than produce a bonus implementation without sufficient practical confidence.
- Do not commit local credentials, environment files, Terraform state, or other secrets. The repository uses ignore rules for local-only files.

## AI reflection

### 1. What did I use AI for across the tasks?

I used A.I tooling like claude and codex as  technical assistants while working through the tasks. Its use varied by task:

- **Task 1:** Helped reason through the Flask application structure, database configuration, endpoints and test approach.
- **Task 2:** Helped with the Dockerfile and Compose configuration, and troubleshooting container build and startup behaviour.
- **Task 3:** Helped reason through EC2 setup, cloud-init/user-data troubleshooting, Nginx and secure instance access.
- **Task 4:** Helped check the S3 configuration and the commands used to verify encryption, access blocking, upload and download.
- **Task 5:** Helped reason through the Terraform resources, dependencies, security-group rules and deployment/verification workflow.
- **Task 6:** Helped develop and troubleshoot the GitHub Actions deployment workflow, OIDC authentication, S3 artifact upload and SSM deployment.
- **Task 7:** Helped design and validate the monitoring configuration, Prometheus alert rules, Grafana panels and Alertmanager notifications.

I used the tools and command output to verify the work rather than treating generated suggestions as proof that something worked.

### 2. Which tools and development workflow did I use?

I used custom A.I tooling and public ai tools like codex and claude, the terminal, Git and GitHub, Python/pytest, Docker and Docker Compose, the AWS CLI, Terraform, GitHub Actions, Prometheus, Grafana, Blackbox Exporter and Alertmanager.

I did not use a formal spec-driven development framework such as Spec Kit, OpenSpec, BMAD, GSD or Superpowers. I worked iteratively: read the requirement, break it into implementation steps, inspect the existing files and environment, make a change, run the relevant validation, investigate failures, update the implementation or documentation, and commit the verified work.

### 3. Give one example where an AI suggestion improved the work.

During Task 2, Docker builds were affected by connectivity problems on the Docker bridge network. An AI-assisted troubleshooting suggestion was to try building with host networking (`docker build --network=host ...`). I tested that workaround and it allowed the image build to complete in my environment. I kept the workaround specific to the build command rather than changing the application's runtime network configuration.


### 4. Give one example where AI output was wrong, incomplete or subtly unsafe, and explain how I caught it.

During Task 6, the initial GitHub Actions OIDC role trust configuration did not match the subject claim actually presented by GitHub Actions. The workflow failed to assume the role. Rather than broadening the trust policy, I inspected the identity/subject information and corrected the trust condition to match the repository's actual immutable identifiers. I then reran the workflow and verified that the deployment succeeded. This reinforced the need to verify identity conditions and permissions instead of accepting an example policy unchanged.

### 5. Name two decisions I made without AI, and explain why I trusted my judgment.

- **Keeping Node Exporter private:** I chose to bind it to localhost and access it through SSM port forwarding rather than expose port 9100 to the internet. Metrics collection did not require a public endpoint, so keeping it private reduced the attack surface.
- **Running the monitoring stack on my Kali workstation:** I chose not to add Prometheus, Grafana and the other monitoring services to the small EC2 application instance. Keeping monitoring separate avoided placing additional resource pressure on the server being monitored.

### 6. Point to one part of the code, configuration or infrastructure I would struggle to defend, and explain why.

I am confident explaining and defending the code, configuration and infrastructure implemented for Tasks 1–7. I deliberately left the bonus virtualization/hypervisor task out because I did not yet have enough practical understanding to implement it responsibly and defend the technical decisions. I preferred to submit work I understood rather than include an implementation I could not justify.
