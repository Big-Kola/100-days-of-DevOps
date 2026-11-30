# Day 06 — EC2 Instance Provisioning

- **Date:** 29 November 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** AWS
- **Day:** 06

## Business Scenario

The Nautilus DevOps team is progressively migrating infrastructure to AWS.

Following earlier work involving virtual networking, security groups, key pairs
and storage, the team requires a virtual server to support its cloud
infrastructure.

The instance must use a supported Amazon Linux image, a cost-conscious instance
type and the existing default network and security configuration.

## Task Requirements

- Instance name: `nautilus-ec2`.
- Operating system: Amazon Linux AMI.
- Instance type: `t2.micro`.
- Create an RSA key pair named `nautilus-kp`.
- Attach the existing `default` security group.
- AWS region: `us-east-1`.

The assignment does not require installing application software, creating a new
VPC, creating a new security group, attaching an Elastic IP or opening additional
network access.

## Implementation Configuration

| Property | Configuration |
|---|---|
| AWS service | Amazon EC2 |
| Implementation method | AWS Management Console |
| Name | `nautilus-ec2` |
| Region | `us-east-1` |
| Actual Availability Zone | `us-east-1b` |
| AMI | Amazon Linux 2023 |
| AMI architecture | x86-64 |
| Instance type | `t2.micro` |
| vCPU | 1 |
| RAM | 1 GiB |
| Key pair name | `nautilus-kp` |
| Required key type | RSA |
| Security group | `default` |
| Network | Existing default VPC |
| Subnet selection | No preference |
| Public IPv4 assignment | Enabled |
| Root volume | 8 GiB `gp3` |
| Root volume IOPS | 3000 |
| Root volume encryption selection | Not encrypted |
| Additional filesystems | None |
| Number of instances | 1 |

The RSA key type was required by the task, but the screenshots only confirmed the
selected key pair name. The cryptographic key type was not independently
inspected.

## Task Interpretation

EC2 provides virtual servers in AWS. The task requires a single virtual server
with a defined name, operating system family, size, authentication key, network
placement and security group.

The existing default VPC and default security group were reused because the task
specifically requires the existing default security group. Creating additional
network resources would exceed the scope of the assignment.

Public IPv4 assignment was enabled so that the instance would receive a public
address. This does not, by itself, guarantee that arbitrary external connections
will succeed. Security group rules, operating system configuration and network
routing must also permit the traffic.

No external SSH connection was required or performed for this assignment. The
instance was provisioned and its configuration was verified through the console.

## Implementation

### Step 1 — Access the AWS Console

I signed in to the provided temporary AWS lab environment and confirmed the
region:

```text
US East (N. Virginia)
us-east-1
```

AWS login credentials and account identifiers are not published in this
repository.

### Step 2 — Navigate to EC2

```text
AWS Management Console
→ EC2
→ Instances
→ Launch instances
```

The EC2 service provides the virtual server provisioning workflow used in this
assignment.

### Step 3 — Configure the Instance Name

```text
nautilus-ec2
```

The EC2 Name field creates a resource tag with the key `Name`.

The tag is separate from the AWS-generated instance identifier. The name provides
a human-readable label in the console, while the instance ID is the unique
identifier used by AWS and the API.

### Step 4 — Select the AMI

I selected Amazon Linux 2023 using the x86-64 architecture.

Operating system compatibility and processor architecture matter because the AMI
determines the initial software environment and the instruction set expected by
the instance type. An image built for the wrong architecture may not boot or may
not run the intended software.

Amazon Linux 2023 is an AWS-supported Linux distribution suitable for general
server workloads and familiar Linux administration.

### Step 5 — Select the Instance Type

```text
t2.micro
```

The selected instance type provides:

```text
1 vCPU
1 GiB RAM
```

This is a small, burstable instance suitable for lightweight workloads, learning
exercises and variable low-volume traffic.

### Step 6 — Configure the Key Pair

I created or selected the newly created key pair:

```text
nautilus-kp
```

The engineering requirement specifies RSA.

The key pair creation workflow normally involves:

1. Choosing a key pair name.
2. Selecting the key type.
3. Selecting a private key file format.
4. Downloading the private key.
5. Storing the private key securely.

RSA is an asymmetric cryptographic algorithm. The public key is associated with
the instance, while the private key remains with the user. The private key must
never be published in a repository, shared in documentation or committed to
version control.

The downloaded private key file and its exact format were not independently
verified in the supplied record, so no claim is made about the specific file
format that was saved.

### Step 7 — Configure Networking

I retained the default VPC.

The default subnet selection was used with no specific Availability Zone
preference.

Public IPv4 assignment was enabled.

AWS ultimately launched the instance in:

```text
us-east-1b
```

Because no Availability Zone was explicitly selected, AWS chose an available
default subnet. The resulting Availability Zone is a property of the launched
instance rather than a value that was manually pinned during configuration.

### Step 8 — Select the Existing Security Group

I selected:

```text
Select existing security group
```

and chose:

```text
default
```

No additional security group was created, and the existing security group's rules
were not modified.

The default security group normally permits inbound traffic from resources
associated with the same security group and permits outbound traffic. It does not
ordinarily permit arbitrary external SSH connections.

### Step 9 — Configure Root Storage

I retained the default root storage configuration:

```text
8 GiB
gp3
3000 IOPS
```

The root volume was configured as unencrypted in the console.

No additional filesystems or volumes were requested.

The root volume contains the operating system and is created automatically during
the EC2 launch process. It is distinct from a separately provisioned EBS volume
that is attached later.

### Step 10 — Review and Launch

I reviewed the instance configuration and launched one EC2 instance.

The review step is important because it provides an opportunity to confirm the
AMI, instance type, key pair, network settings, security group and storage before
resources are created.

### Step 11 — Verify Instance Configuration

The final EC2 instance listing confirmed:

| Attribute | Actual result |
|---|---|
| Name | `nautilus-ec2` |
| Instance state | Running |
| Instance type | `t2.micro` |
| Status checks | Initializing |
| Availability Zone | `us-east-1b` |
| Public IPv4 | Assigned |
| Public IPv4 DNS | Assigned |
| Elastic IP | None |
| IPv6 addresses | None displayed |
| Detailed monitoring | Disabled |
| Security group | `default` |
| Key name | `nautilus-kp` |
| Platform | Linux/UNIX |
| Managed | false |
| Operator | None |

Actual public IP addresses, public DNS hostnames, account identifiers and
instance identifiers are intentionally excluded from this public documentation.

The final listing did not confirm that all health checks had passed. The instance
was running, but its status checks were still initialising.

## Technical Knowledge Acquired

### 1. Amazon EC2

Amazon Elastic Compute Cloud provides resizable computing capacity in AWS.

An EC2 instance is a virtual server with allocated computing, networking and
storage resources.

Today's assignment connects earlier labs:

| Previous assignment | Relevance to EC2 |
|---|---|
| Key pair creation | Authentication |
| Security groups | Network access control |
| VPC creation | Network isolation |
| Subnet creation | Network placement |
| EBS provisioning | Persistent storage |
| Linux administration | Operating system management |

EC2 does not operate in isolation. An instance depends on an AMI, an instance
type, a subnet, a security group, storage and, where required, a key pair.

### 2. Amazon Machine Images

An AMI provides the information necessary to launch an EC2 instance with a
particular operating system and software environment.

The following concepts are related but distinct:

| Concept | Meaning |
|---|---|
| AMI | Template that defines the initial operating system and software environment. |
| Operating system | The software platform running inside the instance, such as Amazon Linux. |
| Processor architecture | The instruction set expected by the image, such as x86-64 or Arm64. |
| Root storage configuration | The size, type and performance of the boot volume. |
| Instance type | The allocated compute, memory and network resources. |

Memory aid:

The AMI determines the initial software environment, while the instance type
determines the computing resources.

### 3. EC2 Instance Type Naming

Using `t2.micro`:

| Component | Meaning |
|---|---|
| `t` | Burstable general-purpose instance family |
| `2` | Instance generation |
| `micro` | Instance size |

Instance families group types by workload characteristics. Generations indicate
successive hardware and platform revisions. Sizes within a family provide
different amounts of CPU, memory and network capacity.

### 4. Burstable CPU Performance

Burstable instances provide a baseline level of CPU performance and can exceed
that baseline for limited periods by consuming CPU credits.

- Baseline CPU performance is the sustained level the instance is designed to
  provide.
- CPU credits accumulate when the instance uses less than its baseline.
- Bursting uses accumulated credits to exceed the baseline temporarily.
- Burstable instances suit lightweight or variable workloads.
- Sustained compute-intensive applications may require a different instance
  family with consistently provisioned CPU capacity.

A `t2.micro` is appropriate for small test servers, low-traffic services and
learning environments. It is not intended for continuously CPU-heavy workloads.

### 5. Instance Generations

Illustrative T-family progression:

| Family | Description |
|---|---|
| T2 | Second-generation burstable instances |
| T3 | Third-generation burstable instances |
| T3a | AMD-based T3 instances |
| T4g | AWS Graviton Arm-based burstable instances |

Instance generation influences hardware and performance characteristics. Newer
generations may offer different price-performance, networking or processor
options, but the appropriate choice depends on compatibility and workload
requirements rather than generation number alone.

### 6. All Generations Console Filter

The EC2 launch interface included an All generations toggle.

This is an instance type selection filter that can expose additional
previous-generation instance types.

It does not change the configuration of an already selected instance type.

The toggle was left disabled because `t2.micro` was already available.

### 7. RSA Key Pairs and SSH Authentication

- A public key is associated with the instance and is not secret.
- A private key is retained by the user and must be protected.
- Asymmetric cryptography uses a key pair in which the private key and public key
  have a mathematical relationship.
- RSA is one asymmetric cryptographic algorithm supported for EC2 key pairs.
- SSH public key authentication uses the private key to prove possession of the
  corresponding public key without transmitting the private key itself.

The private key should be stored with restrictive permissions, backed up securely
where appropriate and never committed to a repository.

A key pair alone does not guarantee SSH connectivity. Successful SSH access also
requires network reachability, appropriate security group rules and a running SSH
service with compatible configuration.

### 8. Default Security Group

The standard default security group normally permits inbound traffic from
resources associated with the same security group and allows outbound traffic.

It does not ordinarily permit arbitrary external SSH connections.

The following are independent requirements:

- Valid authentication credentials.
- Network connectivity.
- Security group rules.
- Operating system permissions.

A valid key pair cannot compensate for a security group that blocks the
connection. Likewise, an open security group cannot compensate for missing or
incorrect credentials.

No external SSH connection was required or performed for this assignment.

### 9. EC2 Networking Architecture

Illustrative architecture:

```text
AWS Region
└── VPC
    └── Subnet
        └── EC2 network interface
            ├── Security group
            ├── Private IP address
            └── Public IP association, if configured
```

A VPC defines the parent network. A subnet places resources within a specific
Availability Zone. The EC2 network interface connects the instance to the subnet.
Security groups control permitted traffic. Public address association determines
whether the instance has a public IPv4 address in addition to its private address.

### 10. Root Volume vs Independent EBS Volume

| Property | Previous EBS assignment | Today's EC2 assignment |
|---|---|---|
| Size | 2 GiB | 8 GiB |
| Volume type | `gp3` | `gp3` |
| Attachment | Independent volume | EC2 root volume |
| Purpose | Future data storage | Bootable operating system and files |
| Creation method | Manual EBS provisioning | Created during EC2 launch |

EBS-backed EC2 instances use persistent storage. The root volume persists when the
instance is stopped, although its lifecycle is tied to the instance. A separately
created EBS volume can be attached, detached and retained independently, subject
to its deletion settings.

### 11. EC2 Instance Lifecycle

Common lifecycle states include:

- Pending.
- Running.
- Stopping.
- Stopped.
- Shutting down.
- Terminated.

A running instance is not necessarily a fully healthy instance. The operating
system may still be booting, status checks may still be initialising, or
application-level health checks may be failing.

### 12. EC2 Status Checks

EC2 status checks provide information about the health of the instance and its
underlying infrastructure.

- System status checks monitor the AWS infrastructure supporting the instance.
- Instance status checks monitor the operating system and instance-level
  configuration.
- Attached EBS status checks, where supported, provide additional visibility into
  volume health.

The actual instance state was Running, while the status checks were Initializing.
The health checks were not confirmed as passed in the supplied record.

### 13. Public IPv4 Address vs Elastic IP

| Property | Automatically assigned public IPv4 | Elastic IP |
|---|---|---|
| Allocation | Automatic when configured | Explicitly allocated |
| Stop and start behaviour | Generally changes | Can remain fixed when retained and associated |
| Reboot behaviour | Normally retained | Normally retained |
| Reassociation to other resources | Not normally supported | Supported |
| Stable public endpoint | Not guaranteed | Supported |

A public IP address is a numeric address. A public DNS hostname is a name that
resolves to an address. The hostname may change if the underlying public address
changes.

A public IP address does not automatically guarantee internet connectivity.
Appropriate routing, security controls and application configuration are also
required.

### 14. EC2 Monitoring

Amazon CloudWatch provides monitoring for AWS resources and applications.

The instance listing displayed detailed monitoring as disabled.

Disabling detailed monitoring does not necessarily mean that all basic EC2 metrics
are unavailable. It changes the granularity and delivery of certain metrics rather
than removing monitoring entirely.

### 15. EC2 Resource Identification

Important identifiers and attributes include:

- Name tag.
- Instance ID.
- AMI ID.
- VPC ID.
- Subnet ID.
- Security group ID.
- Key pair name.
- Public IP.
- Private IP.
- DNS hostname.

Illustrative identifiers are shown below rather than actual lab resource
identifiers:

```text
Name tag:        nautilus-ec2
Instance ID:     i-0123456789abcdef0
AMI ID:          ami-0123456789abcdef0
VPC ID:          vpc-0123456789abcdef0
Subnet ID:       subnet-0123456789abcdef0
Security group:  sg-0123456789abcdef0
```

The Name tag is a label, while the instance ID is the unique resource identifier.
Terraform and other automation tools often reference the identifier rather than
the display name.

### 16. Production Security and Cost Considerations

- Use least-privilege security groups.
- Avoid unnecessary public IP assignment.
- Encrypt EBS storage where appropriate.
- Handle private keys securely.
- Select resources according to workload requirements.
- Monitor instance health.
- Understand that running instances and allocated storage or public addresses can
  incur charges.

These are supplementary production recommendations, not additional changes made
during the assignment.

The lab intentionally used the default security group and an unencrypted root
volume to satisfy the task. A production design would normally review those
choices against the organisation's security baseline.

## Verification Summary

| Requirement | Result |
|---|---|
| Instance name | `nautilus-ec2` |
| Instance type | `t2.micro` |
| Amazon Linux AMI | Confirmed |
| Region | `us-east-1` |
| Key pair name | `nautilus-kp` |
| RSA key type | Required but not independently inspected |
| Security group | `default` |
| Instance running | Confirmed |
| Health checks passed | Not confirmed |
| Official KodeKloud assessment | Not independently confirmed |

## Key Takeaways

- An EC2 instance combines an AMI, instance type, network placement, security
  group, key pair and storage.
- The Name field is a tag, not the unique instance identifier.
- `t2.micro` is a burstable instance with 1 vCPU and 1 GiB of RAM.
- The AMI determines the initial software environment, while the instance type
  determines compute resources.
- A key pair provides authentication material but does not guarantee network
  connectivity.
- The default security group does not ordinarily permit arbitrary external SSH.
- A root volume is created as part of the instance launch and is distinct from an
  independently provisioned EBS volume.
- Running and healthy are related but not identical states.
- Automatically assigned public IPv4 addresses are not equivalent to Elastic IPs.
- Resource identifiers should be handled carefully in public documentation.

## Skills Acquired

- Amazon EC2 provisioning.
- AMI selection.
- Instance type configuration.
- Burstable compute fundamentals.
- SSH key pair configuration.
- AWS security group selection.
- VPC and subnet configuration.
- EBS root storage configuration.
- EC2 lifecycle management.
- Instance configuration verification.
- Public IP and Elastic IP fundamentals.
- Infrastructure monitoring awareness.

## Potential CV Achievement

Provisioned Amazon EC2 instances using the AWS Management Console, configuring
Amazon Linux AMIs, instance types, SSH key pairs, security groups, EBS root
storage and network settings.

## Related References

- [AWS Fundamentals](../../resources/aws-fundamentals.md)
- [Networking Fundamentals](../../resources/networking-fundamentals.md)
- [AWS Learning Track](../README.md)
- [Main Portfolio README](../../README.md)
