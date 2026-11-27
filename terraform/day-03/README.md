# Day 03 — Create an AWS VPC Using Terraform

- **Date:** 27 November 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** Terraform
- **Day:** 03

## Business Scenario

The Nautilus DevOps team is gradually migrating a portion of its existing
infrastructure to AWS.

Rather than migrating the entire infrastructure at once, the team has divided the
migration into smaller, manageable stages to minimise operational disruption,
reduce risks and improve resource management.

As part of establishing the cloud networking infrastructure, the team requires a
new Virtual Private Cloud (VPC) within which future cloud resources can be
deployed.

## Task Requirements

- Create a VPC named `nautilus-vpc`.
- Provision the resource in the `us-east-1` AWS region.
- Use any valid IPv4 CIDR block.
- Implement the configuration using Terraform.
- Use `/home/bob/terraform` as the working directory.
- Define the resource in `main.tf`.
- Reuse the existing AWS provider configuration.

The assignment does not require creating additional subnets, EC2 instances,
security groups or internet gateways.

## Task Interpretation

Before migrating applications and servers to AWS, the organisation needs a
logically isolated network environment.

A VPC provides the networking foundation for deploying and managing cloud
infrastructure.

I selected Terraform because it allows infrastructure to be defined declaratively
through configuration files rather than manually provisioned through the AWS
Management Console.

I selected `10.0.0.0/16` as the VPC's IPv4 CIDR block, providing sufficient address
space for future subnet allocation.

I inspected the existing `provider.tf` configuration and confirmed that the
configured AWS region was `us-east-1`.

There was no need to duplicate the provider configuration in `main.tf` because
Terraform automatically loads the `.tf` configuration files within the same
working directory.

## Implementation

### Step 1 — Terraform Working Directory

The working directory was:

```text
/home/bob/terraform
```

The existing directory contained a provider configuration file.

The VPC resource was defined in `main.tf`.

### Step 2 — Define the VPC Resource

The actual Terraform configuration I wrote was:

```hcl
resource "aws_vpc" "nautilus-vpc" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"

  tags = {
    Name = "nautilus-vpc"
  }
}
```

The implementation is preserved in [`main.tf`](main.tf) within this assignment
directory.

### Step 3 — Terraform Configuration Explanation

| Component | Explanation |
|---|---|
| `resource` | Declares an infrastructure resource managed by Terraform. |
| `aws_vpc` | AWS provider resource type used to provision a VPC. |
| `nautilus-vpc` | Terraform's local resource identifier. |
| `cidr_block` | Specifies the IPv4 address range allocated to the VPC. |
| `10.0.0.0/16` | Private IPv4 network selected for the VPC. |
| `instance_tenancy` | Specifies the default instance tenancy setting for the VPC. |
| `default` | Allows EC2 instances to use shared hardware by default. |
| `tags` | Defines metadata associated with the AWS resource. |
| `Name` | AWS tag used to display a human-readable resource name. |

### Step 4 — Terraform Workflow

The standard Terraform provisioning workflow is:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

| Command | Purpose |
|---|---|
| `terraform init` | Initialises the working directory and required providers. |
| `terraform fmt` | Formats Terraform configuration files consistently. |
| `terraform validate` | Checks configuration syntax and internal consistency. |
| `terraform plan` | Previews proposed infrastructure changes. |
| `terraform apply` | Executes the proposed infrastructure changes. |

The provisioning and state verification were confirmed through terminal output.
The independent execution of every preliminary command was not captured, so the
workflow above describes the standard sequence rather than a verified transcript
of each step.

### Step 5 — Review and Apply the Configuration

The Terraform execution displayed:

```text
Plan: 1 to add, 0 to change, 0 to destroy.
```

The infrastructure change was approved by entering:

```text
yes
```

Terraform successfully created the VPC.

The actual final output was:

```text
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

### Step 6 — Verify Terraform State

The actual verification command executed was:

```bash
tf state list
```

The resulting output was:

```text
aws_vpc.nautilus-vpc
```

The equivalent standard Terraform command is:

```bash
terraform state list
```

This confirms that the VPC is tracked within Terraform state.

A supplementary command for inspecting detailed resource information is:

```bash
terraform state show aws_vpc.nautilus-vpc
```

This command is a reference example and was not confirmed as executed during the
assignment.

## Technical Concepts and Knowledge Gained

### Virtual Private Cloud

A Virtual Private Cloud is a logically isolated virtual network within AWS.

A VPC allows organisations to define and manage their cloud networking
environment.

Resources that can operate within a VPC include:

- EC2 instances.
- Application servers.
- Database servers.
- Load balancers.
- Network interfaces.

A VPC provides the foundation for configuring:

- IPv4 and IPv6 address spaces.
- Subnets.
- Route tables.
- Internet gateways.
- Network access control.
- Security groups.

Creating a VPC does not automatically create application servers or make them
accessible over the internet.

Additional networking and computing resources must be configured according to the
organisation's requirements.

### VPC vs Subnet

| VPC | Subnet |
|---|---|
| Defines the parent virtual network. | Defines a smaller network within a VPC. |
| Can span multiple Availability Zones within a region. | Resides within a single Availability Zone. |
| Contains the overall network address space. | Uses a portion of the VPC's address space. |
| Provides the networking foundation. | Supports network segmentation and resource placement. |

In an earlier AWS console assignment, I created a subnet within an existing
default VPC using the AWS Management Console.

In this Terraform assignment, I created the parent VPC itself through
Infrastructure as Code.

### IPv4 Addressing and CIDR

The selected CIDR block was:

```text
10.0.0.0/16
```

An IPv4 address consists of 32 bits divided into four octets.

Each octet contains eight bits.

The `/16` prefix means that the first 16 bits identify the network, leaving 16 bits
for the remaining address space.

The formula for calculating total IPv4 addresses is:

```text
Total IPv4 addresses = 2^(32 - CIDR prefix)
```

For this VPC:

```text
Total IPv4 addresses = 2^(32 - 16)
                     = 2^16
                     = 65,536
```

| Network property | Value |
|---|---|
| CIDR block | 10.0.0.0/16 |
| Subnet mask | 255.255.0.0 |
| First address | 10.0.0.0 |
| Last address | 10.0.255.255 |
| Total IPv4 addresses | 65,536 |
| Network bits | 16 |
| Remaining address bits | 16 |

These are total addresses within the VPC's address space, not the total number of
usable EC2 addresses.

AWS reserves five IPv4 addresses within each standard subnet.

### Private IPv4 Address Ranges

The standard private IPv4 address ranges are:

| CIDR | Address range |
|---|---|
| 10.0.0.0/8 | 10.0.0.0 – 10.255.255.255 |
| 172.16.0.0/12 | 172.16.0.0 – 172.31.255.255 |
| 192.168.0.0/16 | 192.168.0.0 – 192.168.255.255 |

The selected network `10.0.0.0/16` belongs to the private `10.0.0.0/8` address
range.

These standard private address ranges are distinct from AWS VPC size
requirements.

AWS IPv4 VPC CIDR blocks generally support prefixes between `/16` and `/28`.

### Subnet Planning

The number of equal-sized subnets that can theoretically fit within a VPC is
calculated using:

```text
Number of subnets = 2^(Subnet prefix - VPC prefix)
```

For a `/16` VPC:

| Subnet prefix | Possible equal-sized subnets | Addresses per subnet |
|---|---:|---:|
| /17 | 2 | 32,768 |
| /18 | 4 | 16,384 |
| /19 | 8 | 8,192 |
| /20 | 16 | 4,096 |
| /21 | 32 | 2,048 |
| /22 | 64 | 1,024 |
| /23 | 128 | 512 |
| /24 | 256 | 256 |
| /28 | 4,096 | 16 |

These values represent theoretical address-space capacities. AWS resource quotas
may impose additional limits.

A VPC can contain subnets of different sizes, provided the subnet CIDR blocks:

- Fall within the VPC's address range.
- Do not overlap with existing subnets.
- Have correctly aligned network addresses.
- Meet AWS subnet requirements.

The formula for calculating the third octet increment for prefixes from `/17` to
`/24` is:

```text
Third octet increment = 2^(24 - CIDR prefix)
```

For a `/20` subnet:

```text
2^(24 - 20) = 16
```

Illustrative subnet allocation:

```text
10.0.0.0/20
10.0.16.0/20
10.0.32.0/20
10.0.48.0/20
10.0.64.0/20
```

These are supplementary examples for understanding future network planning. No
additional subnets were created during this assignment.

### Terraform Resource Types and Local Identifiers

Consider:

```hcl
resource "aws_vpc" "nautilus-vpc" {
  cidr_block = "10.0.0.0/16"
}
```

The two labels serve different purposes.

| Label | Purpose |
|---|---|
| `aws_vpc` | Identifies the resource type. |
| `nautilus-vpc` | Identifies the resource locally within Terraform. |

The resource address is:

```hcl
aws_vpc.nautilus-vpc
```

This is not the actual AWS-generated VPC ID.

To retrieve the VPC ID, reference the resource's `id` attribute:

```hcl
aws_vpc.nautilus-vpc.id
```

An illustrative AWS VPC ID would be:

```text
vpc-0123456789abcdef0
```

Terraform resource addresses allow other resources to reference infrastructure
managed within the configuration.

### Terraform Resource Identifier vs AWS Name Tag

The Terraform local resource identifier and AWS Name tag are independent.

For example:

```hcl
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "nautilus-vpc"
  }
}
```

In this illustrative configuration:

- Terraform identifies the resource as `aws_vpc.main`.
- AWS displays the Name tag as `nautilus-vpc`.

The VPC can be created without a Name tag, but the tag is necessary in this
assignment because a specific resource name is required.

Resource tags are useful for identification, organisation, automation and cost
allocation.

### Terraform Resource References and Implicit Dependencies

Terraform allows one resource to reference attributes of another resource.

For example:

```hcl
resource "aws_subnet" "application" {
  vpc_id     = aws_vpc.nautilus-vpc.id
  cidr_block = "10.0.1.0/24"
}
```

The subnet requires the ID of the VPC.

Terraform recognises this reference and understands that the VPC must exist before
the subnet can be provisioned.

This is known as an implicit dependency.

Terraform builds a dependency graph and uses it to determine the appropriate
resource execution order.

The conceptual relationship is:

```text
AWS VPC
   |
   | Provides VPC ID
   v
AWS Subnet
```

This subnet configuration is a supplementary learning example. It was not part of
the actual assignment implementation and is not included in the executable
[`main.tf`](main.tf).

### Instance Tenancy

Instance tenancy determines the default hardware tenancy of EC2 instances launched
within a VPC.

The implemented configuration was:

```hcl
instance_tenancy = "default"
```

| Tenancy | Meaning |
|---|---|
| Default | Instances can normally operate on physical hardware shared with other AWS customers, with logical workload isolation. |
| Dedicated | Instances use physical hardware dedicated to the relevant customer account. |

Dedicated tenancy generally introduces additional costs.

The `instance_tenancy` argument is optional because `default` is already the
default value.

Removing this argument would not change the intended configuration of this VPC.

### Provider Configuration vs Resource Configuration

The project used two configuration files:

```text
terraform/
├── provider.tf
└── main.tf
```

| File | Responsibility |
|---|---|
| provider.tf | Defines the provider configuration, including region and relevant connection settings. |
| main.tf | Defines the infrastructure resources Terraform should manage. |

Terraform automatically processes the `.tf` files in the same module directory as
a single configuration.

It is unnecessary to import `provider.tf` into `main.tf`.

It is also unnecessary to duplicate the existing provider configuration.

The file names are primarily organisational conventions.

Separating provider configurations from resource declarations improves
maintainability and readability.

The existing provider configuration was inspected and its region confirmed as
`us-east-1`; the provider configuration itself is not reproduced here.

### Infrastructure as Code

Infrastructure as Code is the practice of defining and managing infrastructure
using machine-readable configuration files.

Instead of manually creating resources through a graphical console, Terraform
allows engineers to describe their desired infrastructure declaratively.

Benefits include:

- Repeatability.
- Version-controlled infrastructure definitions.
- Consistency across environments.
- Infrastructure change review.
- Improved automation.
- Reduced manual configuration.
- Easier collaboration.

Compare the AWS Console and Terraform approaches:

| AWS Console | Terraform |
|---|---|
| Manual resource provisioning. | Configuration-driven provisioning. |
| Changes are made through graphical interfaces. | Changes are defined in code. |
| Suitable for learning and individual operations. | Suitable for repeatable and automated infrastructure management. |
| Manual changes may be difficult to reproduce consistently. | Configuration can be maintained using version control. |

### Terraform State

Terraform state records the relationship between resource addresses defined in the
configuration and the actual infrastructure resources managed by Terraform.

The local state file is commonly named:

```text
terraform.tfstate
```

For example, Terraform state associates:

```text
aws_vpc.nautilus-vpc
```

with the actual VPC ID assigned by AWS.

The state also maintains information about resource attributes and metadata.

Terraform uses state to help:

- Track managed infrastructure.
- Identify existing resources.
- Compare infrastructure with configuration.
- Determine required changes.
- Manage dependencies.
- Avoid unnecessary duplicate provisioning.

Illustrative relationship:

```text
Terraform configuration
        |
        v
Terraform state
        |
        v
Actual AWS infrastructure
```

Terraform state is not simply a list of resources created during the last
execution.

It maintains the mapping between Terraform-managed infrastructure and real
resource identities.

### Terraform Idempotency

Idempotency means that repeatedly applying an operation produces the same intended
final state without unnecessary additional changes.

Consider the following illustrative scenario:

| Execution | Expected behaviour when configuration and infrastructure remain unchanged |
|---|---|
| First `terraform apply` | Creates the required VPC. |
| Second `terraform apply` | No infrastructure changes required. |
| Third `terraform apply` | No infrastructure changes required. |

Terraform normally compares the desired configuration with its tracked and
refreshed infrastructure information.

It does not create another identical VPC every time `terraform apply` is executed.

This behaviour depends on maintaining the correct state and resource
configuration.

Repeated apply operations were not tested during this assignment.

### Desired State, Actual State and Infrastructure Drift

The desired state is the infrastructure described in Terraform configuration
files.

The actual state is the infrastructure currently existing within the cloud
environment.

Infrastructure drift occurs when actual infrastructure changes independently of
the Terraform configuration.

For example, manually deleting a Terraform-managed VPC through the AWS Console
creates a discrepancy between the desired and actual infrastructure.

When Terraform subsequently refreshes its resource information and generates a
plan, it would normally propose recreating the missing VPC if the configuration
still requires it.

Another illustrative example is changing the VPC's Name tag in the Terraform
configuration.

Terraform would normally update the existing resource tag rather than create a new
VPC.

These scenarios are theoretical examples for revision. They were not executed as
part of this assignment.

### Protecting Terraform State

If Terraform loses its state, it may lose the mapping between its configuration
and existing infrastructure.

Terraform could subsequently attempt to create resources that already exist.

State files can also contain sensitive information, including resource attributes
and confidential values.

Therefore:

- Do not manually delete state files without understanding the consequences.
- Do not publish Terraform state files to GitHub.
- Protect state against unauthorised access.
- Use appropriate remote state storage, access controls and locking mechanisms
  when working collaboratively.

### Terraform Plan, Apply and State Commands

| Command | Purpose |
|---|---|
| `terraform plan` | Previews proposed infrastructure changes. |
| `terraform apply` | Executes the required infrastructure changes. |
| `terraform state list` | Lists resource addresses currently tracked in Terraform state. |
| `terraform state show` | Displays detailed state information about a specified resource. |
| `terraform show` | Displays human-readable information about state or a saved plan. |

Terraform can propose more than resource creation.

A plan may include resource:

- Creation.
- Modification.
- Replacement.
- Deletion.

For example:

```text
Plan: 2 to add, 1 to change, 1 to destroy.
```

This demonstrates why a Terraform plan should be reviewed carefully before
approval.

The `terraform state list` command lists Terraform-managed resource addresses, not
every resource present in an AWS account.

## Verification

The implementation was confirmed through the following actual terminal output:

```text
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

State verification:

```bash
tf state list
```

Actual output:

```text
aws_vpc.nautilus-vpc
```

Final configuration:

| Requirement | Result |
|---|---|
| VPC name | nautilus-vpc |
| Resource type | aws_vpc |
| Terraform resource address | aws_vpc.nautilus-vpc |
| AWS region | us-east-1 |
| IPv4 CIDR block | 10.0.0.0/16 |
| Instance tenancy | default |
| Name tag | nautilus-vpc |
| Resources added | 1 |
| Resources changed | 0 |
| Resources destroyed | 0 |
| Terraform state verification | Confirmed |

The VPC creation was successful.

**Verification status:** Provisioning and Terraform state were confirmed through
terminal output. The official KodeKloud assessment result is not independently
confirmed in this record.

## Key Takeaways

- A VPC establishes the networking foundation for AWS infrastructure.
- CIDR blocks determine the network's address space.
- A `/16` IPv4 network contains 65,536 total addresses.
- Terraform resource identifiers differ from AWS-generated resource IDs.
- AWS Name tags provide human-readable resource identification.
- Resource attributes can be referenced to establish implicit dependencies.
- Terraform automatically loads configuration files within the same module
  directory.
- Terraform state maps resource addresses to actual infrastructure resources.
- Terraform supports idempotent infrastructure management when state and
  configuration are maintained correctly.
- Infrastructure drift represents differences between desired and actual
  infrastructure.
- Terraform plans should be reviewed before applying changes.
- Successful provisioning should be verified through appropriate state and
  infrastructure checks.

## Skills Acquired

- Infrastructure as Code.
- Terraform configuration using HCL.
- AWS VPC provisioning.
- IPv4 CIDR planning.
- Cloud network infrastructure management.
- AWS resource tagging.
- Terraform resource references.
- Infrastructure dependency management.
- Provider configuration management.
- Terraform state management.
- Infrastructure verification.
- Infrastructure drift fundamentals.

## Potential CV Achievement

Provisioned AWS Virtual Private Cloud infrastructure using Terraform, applying
IPv4 CIDR planning, declarative resource configuration, resource tagging and
Terraform state verification.

## Related References

- [Terraform Fundamentals](../../resources/terraform-fundamentals.md)
- [Networking Fundamentals](../../resources/networking-fundamentals.md)
- [AWS Fundamentals](../../resources/aws-fundamentals.md)
- [Terraform Learning Track](../README.md)
