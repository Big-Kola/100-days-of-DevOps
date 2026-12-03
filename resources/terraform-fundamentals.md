# Terraform Fundamentals

A cumulative reference of Terraform concepts used across assignments. Detailed
walkthroughs live in the individual assignment READMEs; this page keeps the
reusable core concise.

## Providers

A provider is a plugin that lets Terraform manage a particular platform, such as
AWS. Provider configuration typically declares the target platform, region and
authentication method.

- Terraform loads every `.tf` file in the same module directory as a single
  configuration. Separate files do not need to be imported into one another.
- Provider configuration belongs in a dedicated file such as `provider.tf`, while
  resources belong in files such as `main.tf`.
- `terraform init` downloads and initialises the required providers.
- Credentials and unverified provider settings should not be published in a
  repository.

In the [Day 03 VPC assignment](../terraform/day-03/README.md), the existing
provider was inspected and its region confirmed as `us-east-1`. The provider
configuration itself is intentionally not reproduced.

## Resources and Arguments

A resource block declares infrastructure that Terraform manages:

```hcl
resource "aws_vpc" "nautilus-vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "nautilus-vpc"
  }
}
```

- The first label (`aws_vpc`) is the resource type.
- The second label (`nautilus-vpc`) is the local resource identifier.
- Arguments such as `cidr_block` describe the desired configuration.
- The resource address is `aws_vpc.nautilus-vpc`, not the AWS-generated ID.
- The AWS `Name` tag is independent of the Terraform local identifier.

See the [Day 03 VPC assignment](../terraform/day-03/README.md) for the full
example and verification.

### Arguments vs Attributes

An **argument** is an input used to configure a resource. An **attribute** is a
property exposed by a resource that can be inspected or referenced.

```hcl
cidr_block = "10.0.0.0/16"          # argument
aws_vpc.devops-vpc.cidr_block       # attribute reference
```

Some properties are both configurable and readable. Others, such as `id` and
`arn`, are generated or computed and are read-only.

| Category | Meaning |
|---|---|
| Required | Necessary configuration input |
| Optional | Configurable input that may be omitted |
| Computed | Value determined through Terraform or the provider |

Some properties are both optional and computed. The marker
`(known after apply)` means Terraform cannot determine the final value during
planning; examples include generated IDs and allocated IPv6 ranges.

Attributes are not exclusively AWS-generated. Some attributes reflect
user-specified arguments or provider defaults.

### CIDR Planning and Business Requirements

An argument can be technically required, required by a business specification or
optional with a default.

- `cidr_block` is technically required for a standard explicitly addressed IPv4
  VPC.
- The exact value may be an engineering choice or a business requirement.
- `instance_tenancy` is optional because `default` is the provider default.
- A `Name` tag is not technically mandatory but may be required by the task.

For an IPv4 VPC:

```text
Total addresses = 2^(32 - prefix)
```

A `/16` VPC contains 65,536 total addresses and a `/24` VPC contains 256. These are
address-space capacities, not usable EC2 address counts.

AWS IPv4 VPC CIDR blocks generally support prefixes between `/16` and `/28`. A
subnet must be the same size as the VPC or smaller, so a `/16` subnet cannot fit
inside a `/24` VPC.

Avoid overlapping CIDR ranges when future VPC peering, routing or hybrid
connectivity is anticipated. See the
[Networking Fundamentals](networking-fundamentals.md) page for the full CIDR and
subnet planning reference.

### Plan Attributes, Tags and Computed Values

A plan can expose attributes that are not arguments in the configuration. These
include identifiers created automatically by AWS, such as default security group,
route table and network ACL identifiers.

| Attribute type | Meaning |
|---|---|
| Explicit argument | Value supplied in configuration. |
| Default value | Value applied by the provider when the argument is omitted. |
| Computed attribute | Value determined during provisioning. |

The marker `(known after apply)` means the value cannot be resolved until the
provider performs the create operation. An unknown value is not a guarantee that
the final value will be non-empty; an optional attribute may resolve to `null`.

Resource-level tags and provider default tags are different:

- `tags` contains the tags explicitly configured on the resource.
- `tags_all` combines resource tags with applicable provider `default_tags`.

```hcl
tags = {
  "Name" = "datacenter-vpc"
}

tags_all = {
  "Name" = "datacenter-vpc"
}
```

The two match when no provider default tags apply.

## IPv6 and Dual-Stack VPCs

An `aws_vpc` can request an Amazon-provided IPv6 CIDR during creation:

```hcl
resource "aws_vpc" "devops-vpc" {
  cidr_block                       = "10.0.0.0/16"
  assign_generated_ipv6_cidr_block = true

  tags = {
    Name = "devops-vpc"
  }
}
```

AWS allocates a `/56` IPv6 prefix. The `aws_vpc` argument is appropriate when
creating a new dual-stack VPC. The separate
`aws_vpc_ipv6_cidr_block_association` resource manages an IPv6 association for an
existing VPC. Adding both for the same allocation would be redundant.

Relevant state attributes include `ipv6_cidr_block`, `ipv6_association_id`,
`ipv6_ipam_pool_id`, `ipv6_netmask_length` and
`ipv6_cidr_block_network_border_group`. A `null` IPAM pool identifier or a
`ipv6_netmask_length` of `0` does not mean the allocated prefix is `/0`.

See the [Day 06 dual-stack VPC assignment](../terraform/day-06/README.md).

## Variables, Locals and Outputs

_To be populated as assignments are completed._

## State Management

Terraform state maps resource addresses in the configuration to real
infrastructure identities. The default local state file is `terraform.tfstate`.

| Command | Purpose |
|---|---|
| `terraform state list` | Lists resource addresses tracked in state. |
| `terraform state show <address>` | Shows detailed state for one resource. |
| `terraform show` | Displays human-readable state or plan information. |

State supports change detection, dependency management and avoidance of duplicate
provisioning. It can contain sensitive values, so it should not be committed to
Git or shared without protection.

`terraform state list` confirms which resource addresses are tracked, but it does
not show their attributes. `terraform state show` displays the recorded attributes
for one resource and is read-only; it displays stored state rather than
necessarily querying live infrastructure. Detailed state inspection is therefore
needed to verify values such as an allocated IPv6 range.

For collaborative work, use remote state storage with access controls and state
locking. Never delete state without understanding the consequences.

### State Security

State can contain sensitive data even when the configuration contains no
hardcoded credentials. Generated private keys, passwords and other secret values
may be stored as attributes.

- Exclude `terraform.tfstate`, `terraform.tfstate.backup`, saved plan files and
  sensitive variable files from version control.
- Marking an attribute as sensitive can redact CLI output, but it does not
  necessarily prevent the value from being written to state.
- Restrict access to state storage and use encryption where appropriate.
- Avoid exporting private key material unless it is genuinely required.
- Retain dependency lock files, but exclude provider caches and confidential
  provider configuration.

### Idempotency and Drift

Idempotency means repeated applies converge on the same intended state rather than
creating duplicate resources. Infrastructure drift is the difference between the
desired state in configuration and the actual state in the cloud, often caused by
manual changes. Terraform refreshes resource information and proposes corrections
during planning.

## Terraform Workflow

| Command | Purpose |
|---|---|
| `terraform init` | Initialises the working directory and required providers. |
| `terraform fmt` | Formats configuration files consistently. |
| `terraform validate` | Checks syntax and internal consistency. |
| `terraform plan` | Previews proposed changes. |
| `terraform apply` | Executes the approved changes. |

Review a plan before approval. A plan can propose creation, modification,
replacement or deletion, for example:

```text
Plan: 2 to add, 1 to change, 1 to destroy.
```

## Dependencies and Meta-arguments

Terraform can infer dependencies from references. In the following example, the
subnet needs the VPC ID, so Terraform provisions the VPC first:

```hcl
resource "aws_subnet" "application" {
  vpc_id     = aws_vpc.nautilus-vpc.id
  cidr_block = "10.0.1.0/24"
}
```

This is an implicit dependency. Explicit dependencies can be declared with
`depends_on` when a relationship cannot be inferred from attribute references.

Common meta-arguments include `count`, `for_each`, `provider`, `depends_on` and
`lifecycle`. Terraform uses the resulting dependency graph to order operations.

### Resource Relationships

Terraform connects resources by passing an attribute of a supplying resource into
an argument of a receiving resource:

```hcl
key_name = aws_key_pair.datacenter-kp.key_name
```

Memory aid: arguments receive, attributes provide, references connect and
dependencies determine creation order.

| Receiving resource | Supplying resource | Receiving argument |
|---|---|---|
| Subnet | VPC | `vpc_id` |
| EC2 instance | Subnet | `subnet_id` |
| EC2 instance | Key pair | `key_name` |
| EC2 instance | Security group | `vpc_security_group_ids` |
| AWS key pair | TLS private key resource | `public_key` |

Resource blocks do not need to appear in dependency order. Terraform builds a
directed dependency graph from references and orders creation accordingly.

### Existing Infrastructure and Data Sources

Dependencies do not have to be created in the same configuration:

| Situation | Approach |
|---|---|
| Resource is created here | Reference its attribute. |
| Resource exists and its identifier is known | Supply the identifier directly. |
| Resource exists but its identifier must be discovered | Use a data source. |

```hcl
ami = "ami-0c101f26f147fa7fd"        # known identifier
security_groups = ["default"]        # existing default VPC security group
```

A `resource` manages a lifecycle. A `data` source retrieves information without
managing the resource. Importing an existing resource is different again: it
brings the resource under Terraform lifecycle management.

A fixed AMI ID gives predictable image selection. A data source is useful when the
image must be discovered dynamically by filters, ownership or architecture, but it
can introduce changes between deployments. AMI IDs are region-specific.

`security_groups` accepts security group names for the default VPC approach,
while `vpc_security_group_ids` accepts explicit identifiers, which are generally
preferred in specific VPCs. `aws_security_group` creates a group,
`aws_default_security_group` adopts a VPC's existing default group, and
`data "aws_security_group"` only reads an existing group.

### AMIs, Data Sources and State Ownership

A data source can discover an existing EC2 instance and supply its identifier to
an AMI resource:

```hcl
data "aws_instance" "ec2" {
  filter {
    name   = "tag:Name"
    values = ["xfusion-ec2"]
  }
}

resource "aws_ami_from_instance" "xfusion-ec2-ami" {
  name               = "xfusion-ec2-ami"
  source_instance_id = data.aws_instance.ec2.id
}
```

`aws_ami_from_instance` creates an AMI from an existing instance. The AMI
registration `name`, the optional `tags.Name` metadata and the Terraform local
identifier are different concepts even when they share a value.

The filter name identifies the AWS property being searched and the values list
identifies acceptable matches. A `Name` tag is not necessarily unique, so
additional filters may be required.

State ownership is a critical safety consideration. A data source only reads
information. If an instance is already managed in state, removing its `resource`
block can cause Terraform to plan its destruction. Replacing a managed resource
with a data source is therefore appropriate only when the instance is not managed
by that configuration or the relationship has been deliberately and safely
addressed. Always review the plan for unintended destruction.

When an instance is already represented by a managed resource, referencing its ID
directly is an alternative:

```hcl
source_instance_id = aws_instance.ec2.id
```

This is a conceptual alternative, not the configuration used in the AMI
assignment.

### AWS CLI Verification and JMESPath

Terraform state records what Terraform knows about a managed resource. It may not
expose every live service property. An AWS CLI query can verify operational state
directly:

```bash
aws ec2 describe-images \
  --image-ids <created-ami-id> \
  --region us-east-1 \
  --query 'Images[0].State' \
  --output text
```

`Images[0].State` uses JMESPath to select the `State` property from the first
image in the returned collection. A result of `available` confirms that the AMI is
ready for use. State inspection and live API verification answer different
questions and are complementary.

### Multiple Providers and Generated Key Material

A configuration can use several providers. The EC2 key pair example uses
`hashicorp/tls` to generate RSA key material and `hashicorp/aws` to register the
public key and create the instance:

```hcl
resource "tls_private_key" "datacenter-key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "datacenter-kp" {
  key_name   = "datacenter-kp"
  public_key = tls_private_key.datacenter-key.public_key_openssh
}
```

`terraform init` discovers and downloads every required provider. The lock file
records the selected provider versions for consistent installation. Terraform
resources are not limited to cloud infrastructure; the TLS private key is a
Terraform-managed object that does not correspond to an AWS resource.

## Modules

_To be populated as assignments are completed._

## Related Assignments

- [Terraform Day 03 — Create an AWS VPC Using Terraform](../terraform/day-03/README.md)
- [Terraform Day 04 — Create a VPC with a Specified CIDR Block](../terraform/day-04/README.md)
- [Terraform Day 06 — Dual-Stack VPC with Amazon-Provided IPv6](../terraform/day-06/README.md)
- [Terraform Day 07 — EC2 Provisioning with an RSA Key Pair](../terraform/day-07/README.md)
- [Terraform Day 08 — Create an AMI from an Existing EC2 Instance](../terraform/day-08/README.md)
