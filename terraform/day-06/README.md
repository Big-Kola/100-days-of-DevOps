# Day 06 — Dual-Stack VPC with Amazon-Provided IPv6

- **Date:** 29 November 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** Terraform
- **Day:** 06

## Business Scenario

The Nautilus DevOps team is preparing network infrastructure for its incremental
AWS migration.

The organisation requires a VPC that supports both IPv4 and IPv6 addressing.

Amazon-provided IPv6 allocation allows AWS to assign the IPv6 address range
automatically, avoiding the need to supply an IPv6 range manually.

## Task Requirements

| Requirement | Value |
|---|---|
| Resource | AWS VPC |
| Name | `devops-vpc` |
| Region | `us-east-1` |
| IPv6 allocation | Amazon-provided IPv6 CIDR |
| Implementation method | Terraform |
| Working directory | `/home/bob/terraform` |
| Configuration file | `main.tf` |

The assignment does not require creating subnets, route tables, internet
gateways, EC2 instances or security groups.

## Independent Research

The Terraform documentation initially consulted was:

https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_ipv6_cidr_block_association

The relevant argument discovered was:

```hcl
assign_generated_ipv6_cidr_block = true
```

The argument is also supported directly by the `aws_vpc` resource.

The documentation most relevant to the implemented resource is:

https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc

The distinction is important:

| Approach | Purpose |
|---|---|
| `aws_vpc` with `assign_generated_ipv6_cidr_block` | Creates a VPC and requests an Amazon-provided IPv6 CIDR during creation. |
| `aws_vpc_ipv6_cidr_block_association` | Associates an IPv6 CIDR with an existing VPC. |

Because the VPC was being created for this assignment, the direct `aws_vpc`
approach was appropriate. A separate association resource would have duplicated
the allocation request.

## Task Interpretation

The task requires a new VPC with an IPv4 CIDR block and an Amazon-generated IPv6
CIDR block.

The assignment did not specify a particular IPv4 range, so I selected
`10.0.0.0/16` independently. It provides a large private address space suitable
for future subnet planning.

Amazon-provided IPv6 allocation is requested declaratively through Terraform. The
provider translates the configuration into the appropriate AWS API request, and
AWS returns the allocated IPv6 range.

The implementation intentionally contains only the VPC resource. Additional
networking resources were outside the scope of the ticket.

## Implementation

### Step 1 — Define the VPC Configuration

The following actual resource configuration was preserved in `main.tf`:

```hcl
resource "aws_vpc" "devops-vpc" {
  cidr_block                       = "10.0.0.0/16"
  assign_generated_ipv6_cidr_block = true

  tags = {
    Name = "devops-vpc"
  }
}
```

No supplementary infrastructure resources were added.

The IPv4 CIDR block was selected independently because the assignment did not
specify a particular IPv4 range.

The configuration is preserved in [`main.tf`](main.tf) within this assignment
directory.

### Step 2 — Standard Terraform Workflow

```bash
terraform init
```

```bash
terraform fmt
```

```bash
terraform validate
```

```bash
terraform plan
```

```bash
terraform apply
```

| Command | Purpose |
|---|---|
| `terraform init` | Initialises the working directory and required providers. |
| `terraform fmt` | Formats Terraform configuration files consistently. |
| `terraform validate` | Checks configuration syntax and internal consistency. |
| `terraform plan` | Previews proposed infrastructure changes. |
| `terraform apply` | Executes the approved infrastructure changes. |

The plan, apply and state inspection results were confirmed through terminal
output. The independent execution of every preliminary command was not captured,
so the workflow above describes the standard sequence rather than a verified
transcript of each preliminary step.

### Step 3 — Review the Terraform Plan

Actual relevant plan attributes:

```hcl
assign_generated_ipv6_cidr_block = true
cidr_block                       = "10.0.0.0/16"
enable_dns_support               = true
instance_tenancy                 = "default"

ipv6_association_id = (known after apply)
ipv6_cidr_block     = (known after apply)

tags = {
  "Name" = "devops-vpc"
}
```

Actual plan summary:

```text
Plan: 1 to add, 0 to change, 0 to destroy.
```

The `(known after apply)` markers show that Terraform could not determine the
final values during planning. AWS generates the association identifier and
allocates the IPv6 range only when the resource is created.

### Step 4 — Apply the Configuration

Actual successful result:

```text
aws_vpc.devops-vpc: Creation complete after 10s
```

```text
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

Actual resource identifiers are removed from this public output.

The apply result confirms that Terraform created one resource and did not modify
or destroy any existing resources.

### Step 5 — Verify Terraform State

```bash
tf state list
```

Actual output:

```text
aws_vpc.devops-vpc
```

The `tf` command was used in the lab as a shorthand for the standard `terraform`
CLI. The standard equivalent is:

```bash
terraform state list
```

The output confirms that Terraform tracks the VPC under the resource address
`aws_vpc.devops-vpc`.

### Step 6 — Inspect Detailed Resource Attributes

```bash
tf state show aws_vpc.devops-vpc
```

The resource state confirmed that the Amazon-provided IPv6 block was successfully
allocated.

Relevant verified attributes:

```hcl
assign_generated_ipv6_cidr_block     = true
cidr_block                           = "10.0.0.0/16"
enable_dns_hostnames                 = false
enable_dns_support                   = true
enable_network_address_usage_metrics = false
instance_tenancy                     = "default"
ipv6_cidr_block                      = "2001:db8:abcd:1200::/56"
ipv6_cidr_block_network_border_group = null
ipv6_ipam_pool_id                    = null
ipv6_netmask_length                  = 0
dhcp_options_id                      = "default"
```

For public documentation, the actual allocated IPv6 range has been replaced with
the documentation prefix `2001:db8:abcd:1200::/56`. The verified prefix length is
`/56`, and the allocation succeeded.

An IPv6 association ID was also present in the state. It is not reproduced here.

The original and main route table identifiers were identical.

The ARN confirmed the region as `us-east-1`.

The all-zero owner ID observed in the state is consistent with the simulated AWS
lab environment and is not a production account identifier.

## Technical Knowledge Acquired

### 1. Dual-Stack Networking

A dual-stack network supports both IPv4 and IPv6.

The implemented VPC contains:

```text
IPv4: 10.0.0.0/16
IPv6: Amazon-provided /56
```

Supporting both address families can be useful during infrastructure migration.
Existing IPv4 services can continue to operate while new services, networks or
partners begin to use IPv6.

Creating a dual-stack VPC does not automatically configure every EC2 instance for
IPv6.

Future infrastructure may require:

- IPv6-enabled subnets.
- Appropriate network interface address assignment.
- IPv6 routes.
- Security group rules.
- Network ACL rules.

None of these additional configurations were implemented during this assignment.

### 2. IPv4 vs IPv6

| Property | IPv4 | IPv6 |
|---|---|---|
| Address length | 32 bits | 128 bits |
| Representation | Decimal | Hexadecimal |
| Address separator | Dot | Colon |
| Example | `10.0.0.10` | `2001:db8::10` |
| Total possible addresses | 2^32 | 2^128 |

IPv4 address exhaustion is the depletion of the available 32-bit address space.
IPv6 provides a substantially larger address space, removing the practical
scarcity that drove techniques such as NAT and careful address conservation.

### 3. Understanding IPv6 Address Representation

An IPv6 address consists of eight groups of 16 bits.

Documentation-safe example:

```text
2001:0db8:1234:ab00:0000:0000:0000:0000
```

Compressed representation:

```text
2001:db8:1234:ab00::
```

Two compression rules apply:

- Leading zeros within a 16-bit group may be omitted.
- One consecutive sequence of zero groups may be replaced by `::`.

The `::` compression may appear only once in a valid address, because otherwise
the original number of zero groups could not be determined unambiguously.

The documentation prefix `2001:db8::/32` is reserved for illustrative examples
and should not be treated as a production allocation.

### 4. IPv4 and IPv6 CIDR Calculations

IPv4 formula:

```text
Total IPv4 addresses = 2^(32 - prefix)
```

For the implemented `/16` network:

```text
2^(32 - 16) = 65,536
```

IPv6 formula:

```text
Total IPv6 addresses = 2^(128 - prefix)
```

For the Amazon-provided `/56` network:

```text
2^(128 - 56)
= 2^72
= 4,722,366,482,869,645,213,696
```

These values describe theoretical address-space capacity, not the number of
resources AWS permits an account to deploy.

### 5. IPv6 Subnet Planning

As supplementary learning material, a `/56` IPv6 address range can be divided
into `/64` subnets.

```text
Number of /64 subnets = 2^(64 - 56)
                      = 256
```

Each `/64` subnet contains:

```text
2^(128 - 64) = 2^64 addresses
```

This is theoretical subnet planning. No IPv6 subnets were provisioned during the
assignment.

A `/64` is commonly used for IPv6 subnets because it provides a very large host
address space and aligns with standard IPv6 operational practices.

### 6. Amazon-Provided IPv6 Allocation

```hcl
assign_generated_ipv6_cidr_block = true
```

AWS automatically allocates an IPv6 CIDR with a `/56` prefix.

The user does not directly choose the address range or prefix size through this
argument.

The default value is `false`. Setting the argument to `true` requests the
allocation during VPC creation.

### 7. VPC Resource vs IPv6 Association Resource

| Terraform resource | Purpose |
|---|---|
| `aws_vpc` | Creates a VPC and can request IPv6 allocation during creation |
| `aws_vpc_ipv6_cidr_block_association` | Manages an IPv6 CIDR association for a VPC |

The direct `aws_vpc` approach was sufficient for this assignment.

A separate association resource would be appropriate when adding IPv6 to an
existing VPC or when managing the association independently. Adding both for the
same allocation would be redundant.

### 8. Terraform Arguments vs Attributes

This was an important technical concept discussed during today's assignment.

An argument is an input used to configure a resource.

An attribute is a property exposed by a resource that can be inspected or
referenced.

Use the car-order analogy:

- Arguments are the colour, engine and transmission requested when ordering a
  car.
- Attributes are the delivered car's properties, including the requested
  specifications and manufacturer-generated identification details.

Terraform example:

```hcl
cidr_block = "10.0.0.0/16"
```

Here, `cidr_block` is being configured as an argument.

```hcl
aws_vpc.devops-vpc.cidr_block
```

Here, `cidr_block` is being accessed as a resource attribute.

The same property can be both configurable and readable.

| Property | Configurable argument | Readable attribute |
|---|---|---|
| `cidr_block` | Yes | Yes |
| `instance_tenancy` | Yes | Yes |
| `tags` | Yes | Yes |
| `assign_generated_ipv6_cidr_block` | Yes | Yes |
| `id` | No | Yes |
| `arn` | No | Yes |
| `default_security_group_id` | No | Yes |

Not all attributes are values generated exclusively by AWS. Some attributes
reflect user-specified arguments or provider defaults.

### 9. Required, Optional and Computed Properties

| Category | Meaning |
|---|---|
| Required | Necessary configuration input |
| Optional | Configurable input that may be omitted |
| Computed | Value determined through Terraform or the provider |

Some provider properties may be both optional and computed.

The marker:

```text
(known after apply)
```

means that Terraform cannot yet determine the final value during planning.

Examples include generated resource IDs and allocated IPv6 ranges. The value is
resolved after the provider performs the create operation.

### 10. Attributes as Arguments for Other Resources

Illustrative example:

```hcl
resource "aws_subnet" "application" {
  vpc_id     = aws_vpc.devops-vpc.id
  cidr_block = "10.0.1.0/24"
}
```

In:

```hcl
vpc_id = aws_vpc.devops-vpc.id
```

the left-hand side is the subnet's configuration argument.

The right-hand side is a reference to the VPC's ID attribute.

Terraform uses the reference to establish an implicit dependency.

Memory aid:

Arguments tell Terraform what is wanted. Attributes describe what the resource
has. An attribute from one resource can become an argument for another.

This subnet was not implemented.

### 11. IPv6 State Attributes

| Attribute | Meaning |
|---|---|
| `assign_generated_ipv6_cidr_block` | Requests Amazon-generated IPv6 allocation |
| `ipv6_cidr_block` | Allocated IPv6 address range |
| `ipv6_association_id` | Identifier of the IPv6 CIDR association |
| `ipv6_ipam_pool_id` | IPAM pool identifier when applicable |
| `ipv6_netmask_length` | Requested IPv6 netmask length for relevant allocation mechanisms |
| `ipv6_cidr_block_network_border_group` | Applicable IPv6 network advertisement location group |

The actual state values are explained below:

- `ipv6_ipam_pool_id` was `null` because no IPAM pool was specified.
- `ipv6_netmask_length` was `0` because no explicit netmask length was requested
  through that argument.
- The actual allocated IPv6 CIDR still had a `/56` prefix.
- `ipv6_cidr_block_network_border_group` was `null` in the recorded lab state.

`ipv6_netmask_length = 0` must not be interpreted as an actual allocated `/0`
network. It reflects the absence of an explicit netmask-length request.

### 12. AWS IP Address Manager

AWS IP Address Manager is a service for planning, tracking and managing IP address
allocations.

It can help with:

- Central address planning.
- Pool-based allocation.
- Allocation history and monitoring.
- Consistent addressing across accounts and networks.

The difference between allocation methods is important:

| Method | Description |
|---|---|
| Amazon-provided allocation | AWS selects and returns an address range. |
| IPAM pool allocation | The range is drawn from a managed pool. |
| Explicit allocation | An address or range is specified where the platform supports it. |

The assignment did not use IPAM.

### 13. Terraform State Verification

| Command | Purpose |
|---|---|
| `terraform state list` | Lists Terraform-managed resource addresses |
| `terraform state show` | Displays recorded attributes for one resource |
| `terraform show` | Displays state or saved plan information |

`terraform state list` alone was insufficient to verify the IPv6 allocation
because it only confirms that the resource address exists in state. It does not
show the allocated IPv6 range.

Detailed state inspection established that the requested IPv6 block had actually
been recorded.

`terraform state show` is read-only. It displays stored state information rather
than necessarily querying live AWS infrastructure.

### 14. Review of Previously Studied VPC Attributes

Today's resource state confirmed:

- DNS support enabled.
- DNS hostnames disabled.
- Network Address Usage metrics disabled.
- Default instance tenancy.
- Default DHCP options.
- Main and original route tables sharing the same identifier.

These values are consistent with a standard VPC created with provider defaults.
They were studied in the previous Terraform VPC assignment and are not repeated in
full here.

### 15. Comparison of Previous Terraform VPC Assignments

| Property | First VPC | Second VPC | Today's VPC |
|---|---|---|---|
| Name | `nautilus-vpc` | `datacenter-vpc` | `devops-vpc` |
| IPv4 CIDR | `10.0.0.0/16` | `192.168.0.0/24` | `10.0.0.0/16` |
| IPv6 allocation | No | No | Yes |
| Network type | IPv4 | IPv4 | Dual-stack |
| IPv4 addresses | 65,536 | 256 | 65,536 |
| IPv6 prefix | None | None | `/56` |

These were separate lab environments and are not necessarily networks deployed
together in one AWS account.

If separate networks must communicate in a future production environment,
overlapping CIDR blocks would be a significant consideration. Overlapping address
spaces can prevent straightforward routing, peering or hybrid connectivity without
network address translation or re-addressing.

## Verification Summary

| Requirement | Result |
|---|---|
| VPC name | `devops-vpc` |
| Region | `us-east-1`, confirmed by ARN |
| IPv4 CIDR | `10.0.0.0/16` |
| Amazon-generated IPv6 allocation | `true` |
| Actual IPv6 prefix | `/56` |
| IPv6 association ID | Present |
| Resources added | 1 |
| Resources changed | 0 |
| Resources destroyed | 0 |
| Terraform state list | Confirmed |
| Terraform state show | Confirmed |
| Official KodeKloud assessment | Not independently confirmed |

## Key Takeaways

- A dual-stack VPC supports both IPv4 and IPv6 addressing.
- `assign_generated_ipv6_cidr_block = true` requests an Amazon-provided IPv6
  allocation during VPC creation.
- Amazon-provided IPv6 allocation uses a `/56` prefix.
- A separate `aws_vpc_ipv6_cidr_block_association` resource is not required when
  the allocation is requested directly on a new `aws_vpc`.
- Arguments configure a resource; attributes describe it.
- The same property can often be both configurable and readable.
- `(known after apply)` represents a value that will be resolved after creation.
- An attribute from one resource can become an argument for another, creating an
  implicit dependency.
- `terraform state list` confirms resource tracking, while
  `terraform state show` confirms recorded attributes such as the IPv6 allocation.
- A dual-stack VPC does not automatically make existing instances dual-stack.

## Skills Acquired

- Terraform documentation research.
- Infrastructure as Code.
- IPv6 network provisioning.
- Dual-stack VPC architecture.
- Amazon-generated IPv6 allocation.
- IPv4 and IPv6 CIDR calculations.
- IPv6 subnet planning fundamentals.
- Terraform argument and attribute interpretation.
- Computed resource properties.
- Resource references.
- Implicit dependency management.
- Terraform state inspection.
- Infrastructure verification.

## Potential CV Achievement

Provisioned dual-stack AWS VPC infrastructure using Terraform, implementing IPv4
and Amazon-generated IPv6 CIDR allocation and verifying resource configuration
through detailed Terraform state inspection.

## Related References

- [Terraform Fundamentals](../../resources/terraform-fundamentals.md)
- [Networking Fundamentals](../../resources/networking-fundamentals.md)
- [AWS Fundamentals](../../resources/aws-fundamentals.md)
- [Terraform Learning Track](../README.md)
- [Main Portfolio README](../../README.md)
