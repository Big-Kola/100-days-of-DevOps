# 100 Days of DevOps — Engineering Portfolio

This repository documents my hands-on DevOps engineering training through the
KodeKloud Engineer platform, the 100 Days of DevOps challenge and additional
learning tracks. It is both a professional portfolio and a personal technical
revision resource.

Each assignment is documented to explain what the task was, the business problem
behind it, how I interpreted the requirements, how I implemented and verified the
solution, and the engineering concepts I learned along the way.

## Purpose

- Record practical, reproducible engineering work.
- Demonstrate understanding of the underlying concepts, not just command recall.
- Build a truthful portfolio of hands-on training experience.
- Provide a structured revision resource for interviews and future work.

> All work documented here is hands-on training in simulated lab environments. It
> is not professional employment or production infrastructure experience.

## Learning Tracks

| Track | Description | Index |
|---|---|---|
| Linux and System Administration | Users, permissions, services, SSH hardening, storage and networking. | [linux-devops/README.md](linux-devops/README.md) |
| 100 Days of DevOps | The core daily challenge covering Linux, Git, containers, CI/CD, Kubernetes and more. | [linux-devops/README.md](linux-devops/README.md) |
| Amazon Web Services | EC2, VPC, S3, IAM, RDS and related cloud services. | [aws/README.md](aws/README.md) |
| Terraform and IaC | Providers, resources, variables, state and modules. | [terraform/README.md](terraform/README.md) |
| Kubernetes | Pods, manifests, workloads and container orchestration. | [kubernetes/README.md](kubernetes/README.md) |
| Artificial Intelligence and Python Automation | Python scripting, APIs and AI-assisted automation. | [ai/README.md](ai/README.md) |
| MLOps | Machine learning operations and deployment workflows. | [mlops/README.md](mlops/README.md) |

## Progress

The tables below are updated as assignments are documented and verified. Empty
tables indicate that no assignments have been documented yet.

### 100 Days of DevOps

| Day | Assignment | Main concepts | Status |
|---|---|---|---|
| [01](linux-devops/day-01/README.md) | Linux User Setup with a Non-Interactive Shell | Service accounts, login shells | Implemented |
| [02](linux-devops/day-02/README.md) | Temporary Linux User with Account Expiration | Account expiration, lifecycle | Verified |
| [03](linux-devops/day-03/README.md) | Disable Direct Root SSH Login Across Multiple Servers | OpenSSH, access control | Implemented |
| [04](linux-devops/day-04/README.md) | Bash Script Execution Permissions | chmod, least privilege | Verified |
| [05](linux-devops/day-05/README.md) | SELinux Installation and Configuration | SELinux, MAC, package management | Verified |
| [06](linux-devops/day-06/README.md) | Cron Job Scheduling Across Application Servers | Cron, systemd, package management | Implemented |
| [07](linux-devops/day-07/README.md) | Passwordless SSH Authentication from a Jump Host | SSH keys, ED25519, public key authentication | Implemented |
| [08](linux-devops/day-08/README.md) | System-Wide Ansible Installation | Ansible, pip3, version pinning, PATH, symbolic links | Verified |
| [09](linux-devops/day-09/README.md) | MariaDB Service Troubleshooting and Recovery | systemd diagnostics, ownership, sockets, SQL verification | Verified |

### AWS

| Task | Assignment | Main concepts | Status |
|---|---|---|---|
| [05](aws/day-05/README.md) | Create an EBS Volume | EBS, gp3, block storage, IOPS | Implemented |
| [06](aws/day-06/README.md) | EC2 Instance Provisioning | EC2, AMIs, key pairs, security groups, EBS | Implemented |
| [07](aws/day-07/README.md) | EC2 Instance Right-Sizing | EC2, vertical scaling, CPU credits, FinOps | Verified |
| [08](aws/day-08/README.md) | Enable EC2 Stop Protection | EC2 guardrails, lifecycle protection, defence in depth | Verified |
| [09](aws/day-09/README.md) | Enable EC2 Termination Protection | EC2 guardrails, `DisableApiTermination`, EBS lifecycle | Verified |

### Terraform

| Task | Assignment | Main concepts | Status |
|---|---|---|---|
| [03](terraform/day-03/README.md) | Create an AWS VPC Using Terraform | VPC, IPv4 CIDR planning, Terraform resources and state | Verified |
| [04](terraform/day-04/README.md) | Create a VPC with a Specified CIDR Block | VPC, specified CIDR, plan attributes, state | Verified |
| [06](terraform/day-06/README.md) | Dual-Stack VPC with Amazon-Provided IPv6 | IPv6, dual-stack VPC, arguments and attributes, state | Verified |
| [07](terraform/day-07/README.md) | EC2 Provisioning with an RSA Key Pair | Resource relationships, key pairs, implicit dependencies, state security | Implemented |
| [08](terraform/day-08/README.md) | Create an AMI from an Existing EC2 Instance | Data sources, AMIs, EBS snapshots, state verification | Verified |

### Kubernetes

| Day | Assignment | Main concepts | Status |
|---|---|---|---|
| [01](kubernetes/day-01/README.md) | Declarative Pod Creation | Pods, YAML manifests, labels, `kubectl apply`, readiness | Verified |

### AI and Python Automation

| Task | Assignment | Main concepts | Status |
|---|---|---|---|
| — | No assignments documented yet | — | — |

### MLOps

| Task | Assignment | Main concepts | Status |
|---|---|---|---|
| — | No assignments documented yet | — | — |

## Technologies and Tools

Tools and concepts covered so far include:

- Linux user and account management (`useradd`, `chage`).
- OpenSSH server configuration and systemd service management.
- Linux file permissions and `chmod`.
- Secure remote administration over SSH.
- Cron scheduling, cronie and root crontab management.
- Linux package management with `rpm`, `yum` and `dnf`.
- SELinux, Mandatory Access Control, security contexts and package verification.
- Shell output redirection and service log inspection.
- Amazon EC2 provisioning, AMIs, key pairs and security groups.
- Amazon EBS block storage, `gp3` performance, IOPS and encryption fundamentals.
- AWS VPC provisioning, IPv4 CIDR planning and dual-stack IPv6 networking.
- AWS route tables, network ACLs, DNS, DHCP and Availability Zone awareness.
- Terraform workflow, arguments, attributes, resource references and state.
- SSH key-based authentication, ED25519 key generation and non-interactive access.
- EC2 right-sizing, vertical scaling, CPU credits and FinOps cost awareness.
- Interconnected Terraform resources, implicit dependencies and state security.
- Ansible installation, Python package management and version pinning.
- Linux `PATH` resolution, symbolic links and system-wide command accessibility.
- EC2 stop protection and termination protection, lifecycle guardrails and defence in depth.
- MariaDB service recovery, systemd preparation stages and SQL verification.
- Filesystem ownership diagnosis, TCP socket inspection and minimal remediation.
- Terraform data sources, existing infrastructure discovery and AMI creation.
- AWS CLI verification and JMESPath query filtering.
- Kubernetes Pods, declarative YAML manifests, labels and `kubectl`.
- Container images, registries, tags and readiness verification.

Python, AI services and MLOps tooling are added as those tracks progress.

## Cross-Assignment Learning

Today's assignments demonstrate three complementary operational capabilities:

| Learning track | Engineering responsibility |
|---|---|
| Linux | Diagnose and restore an unavailable database service. |
| AWS | Prevent accidental infrastructure deletion. |
| Terraform | Create reusable machine images from existing infrastructure. |

1. Troubleshooting and recovery.
2. Infrastructure protection.
3. Repeatable provisioning.

These capabilities support operational reliability, infrastructure resilience,
preventive controls, disaster recovery, configuration management, Infrastructure
as Code and defence in depth. The AWS and Terraform labs were separate training
environments; they did not operate on the same EC2 instance, and the generated AMI
does not contain the MariaDB environment from the Linux assignment.

## Repository Structure

```text
100-days-of-DevOps/
├── README.md
├── AGENTS.md          # Documentation standards and repository conventions
├── .gitignore
├── linux-devops/     # Linux, system administration and the 100 Days challenge
├── aws/              # AWS console and CLI assignments
├── terraform/        # Infrastructure as Code assignments
├── kubernetes/       # Container orchestration assignments
├── ai/               # Python automation and AI assignments
├── mlops/            # MLOps assignments
└── resources/        # Cumulative technical reference notes
```

## Documentation Standard

Every assignment README follows a consistent structure: business scenario, task
requirements, task interpretation, implementation, command explanations, technical
concepts, verification, key takeaways, skills acquired and a CV achievement. The
full conventions are recorded in [AGENTS.md](AGENTS.md).

## Reference Material

- [Linux Command Reference](resources/linux-command-reference.md)
- [Linux Administration Fundamentals](resources/linux-administration-fundamentals.md)
- [Networking Fundamentals](resources/networking-fundamentals.md)
- [AWS Fundamentals](resources/aws-fundamentals.md)
- [Terraform Fundamentals](resources/terraform-fundamentals.md)
- [Ansible Fundamentals](resources/ansible-fundamentals.md)
- [Kubernetes Fundamentals](resources/kubernetes-fundamentals.md)
- [Python and AI Fundamentals](resources/python-and-ai-fundamentals.md)
