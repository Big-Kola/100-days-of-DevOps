# Day 04 — Create a VPC with a Specified CIDR Block

- **Date:** 28 November 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** Terraform
- **Day:** 04

## Business Scenario

The Nautilus DevOps team is gradually migrating its infrastructure to AWS.

The organisation intends to provision different services within separate Virtual
Private Clouds to support network isolation and controlled infrastructure
deployment.

Today's assignment requires creating a VPC with a specifically assigned IPv4
address range.

## Task Requirements

| Requirement | Value |
|---|---|
| Resource | AWS VPC |
| Name | `datacenter-vpc` |
| Region | `us-east-1` |
| IPv4 CIDR block | `192.168.0.0/24` |
| Implementation method | Terraform |
| Working directory | `/home/bob/terraform` |
| Configuration file | `main.tf` |

Unlike the previous VPC assignment, where any valid IPv4 CIDR block was permitted,
today's assignment specifies the exact CIDR block.

## Task Sequencing

This assignment is the next VPC task after Terraform Day 03, which created
`nautilus-vpc` with an independently selected CIDR block. It is therefore
documented as Day 04.

Terraform Day 06 later created the dual-stack `devops-vpc`. The day numbering in
this track follows the platform task sequence rather than assuming that every
learning track reaches the same day number on the same calendar date.

## Task Interpretation

A VPC is a logically isolated virtual network. Its CIDR block defines the IPv4
address space available to subnets and resources inside it.

The previous assignment allowed the engineer to choose a range. This assignment
removes that discretion: the business has specified `192.168.0.0/24`, and the
configuration must match it exactly.

The scope was limited to the VPC resource. Subnets, route table associations,
internet gateways, security groups and EC2 instances were outside the ticket.

The exact provider configuration was not captured for today's assignment, so no
provider file is reproduced here. The successful plan, apply and state
verification were confirmed; the region was required to be `us-east-1` but was not
independently verified from today's screenshots.

## Implementation

### Step 1 — Reuse Previous Terraform Knowledge

The previous assignment provisioned:

```text
VPC name: nautilus-vpc
CIDR: 10.0.0.0/16
```

Today's assignment required:

```text
VPC name: datacenter-vpc
CIDR: 192.168.0.0/24
```

The existing resource syntax was independently adapted without needing to research
the entire Terraform workflow again. The resource type remained `aws_vpc`; the
local identifier, CIDR block and tag changed.

### Step 2 — Define the Resource

The actual implemented `main.tf` configuration was:

```hcl
resource "aws_vpc" "datacenter-vpc" {
  cidr_block       = "192.168.0.0/24"
  instance_tenancy = "default"

  tags = {
    Name = "datacenter-vpc"
  }
}
```

| Component | Explanation |
|---|---|
| `resource` | Declares infrastructure managed by Terraform. |
| `aws_vpc` | AWS provider resource type for a VPC. |
| `datacenter-vpc` | Terraform's local resource identifier. |
| `cidr_block` | The exact IPv4 range required by the business. |
| `192.168.0.0/24` | Private IPv4 network with 256 total addresses. |
| `instance_tenancy` | Default hardware tenancy for instances in the VPC. |
| `default` | Allows shared hardware, which is also the provider default. |
| `tags` | Resource metadata. |
| `Name` | Human-readable AWS tag. |

No supplementary resources were added to the executable configuration. The
implementation is preserved in [`main.tf`](main.tf).

### Step 3 — Terraform Provisioning Workflow

The standard provisioning workflow is:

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
| `terraform fmt` | Formats configuration files consistently. |
| `terraform validate` | Checks syntax and internal consistency. |
| `terraform plan` | Previews proposed changes. |
| `terraform apply` | Executes the approved changes. |

These are standard reference commands. The successful apply operation and
subsequent state verification were confirmed; the independent execution of every
preliminary command was not captured.

### Step 4 — Review the Terraform Plan

The actual Terraform plan displayed:

```text
Plan: 1 to add, 0 to change, 0 to destroy.
```

Relevant planned attributes:

```hcl
cidr_block         = "192.168.0.0/24"
enable_dns_support = true
instance_tenancy   = "default"

tags = {
  "Name" = "datacenter-vpc"
}

tags_all = {
  "Name" = "datacenter-vpc"
}
```

The plan confirms that one VPC would be created and that no existing resources
would be modified or destroyed. The CIDR block matches the business specification
exactly.

Attributes such as the VPC ID, ARN and automatically created component identifiers
were computed by AWS and therefore could not be known before apply. Their final
values are not invented in this documentation.

### Step 5 — Provision the VPC

Actual successful output:

```text
aws_vpc.datacenter-vpc: Creating...
aws_vpc.datacenter-vpc: Creation complete after 1s
```

```text
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

The AWS-generated VPC identifier is intentionally excluded from this public
documentation.

### Step 6 — Verify Terraform State

The actual command executed was:

```bash
tf state list
```

Actual output:

```text
aws_vpc.datacenter-vpc
```

The equivalent standard command is:

```bash
terraform state list
```

A supplementary command for inspecting resource attributes is:

```bash
terraform state show aws_vpc.datacenter-vpc
```

`state show` was not confirmed as executed during this assignment, so its output is
not reproduced.

## Technical Knowledge Acquired

### 1. Comparing VPC CIDR Sizes

| Property | Previous VPC | Today's VPC |
|---|---|---|
| Name | `nautilus-vpc` | `datacenter-vpc` |
| CIDR | `10.0.0.0/16` | `192.168.0.0/24` |
| Network bits | 16 | 24 |
| Remaining address bits | 16 | 8 |
| Subnet mask | `255.255.0.0` | `255.255.255.0` |
| Total addresses | 65,536 | 256 |

Formula:

```text
Total IPv4 addresses = 2^(32 - CIDR prefix)
```

For today's network:

```text
2^(32 - 24) = 2^8 = 256
```

These are total addresses in the VPC address space, not the number of usable EC2
addresses. AWS reserves addresses within each standard subnet.

`192.168.0.0/24` belongs to the private `192.168.0.0/16` range, so it is suitable
for internal cloud networking and does not require public address allocation.

### 2. Subnet Planning Within a /24 VPC

| Subnet prefix | Number of equal-sized subnets | Total addresses per subnet | Usable AWS IPv4 addresses per standard subnet |
|---|---:|---:|---:|
| `/24` | 1 | 256 | 251 |
| `/25` | 2 | 128 | 123 |
| `/26` | 4 | 64 | 59 |
| `/27` | 8 | 32 | 27 |
| `/28` | 16 | 16 | 11 |

Illustrative `/26` allocation:

```text
192.168.0.0/26
192.168.0.64/26
192.168.0.128/26
192.168.0.192/26
```

A `/16` subnet cannot fit inside a `/24` VPC because a `/16` contains 65,536
addresses, while the entire `/24` VPC contains only 256. A subnet must be the same
size as the VPC or smaller, meaning its prefix must be equal to or longer than the
VPC prefix.

These subnets were not provisioned during the assignment.

### 3. Required vs Optional Terraform Arguments

There are three useful categories:

- An argument technically required by Terraform or AWS.
- An argument required by a business specification.
- An optional argument with a default value.

For a standard explicitly addressed IPv4 VPC, a CIDR block must be specified. AWS
IP Address Manager can alternatively allocate a CIDR block from an appropriate
configured pool, but the assignment did not use IPAM.

The business requirement made both the CIDR block and the `Name` tag mandatory for
this task even though Terraform does not require a particular tag value.

`instance_tenancy` is optional because `default` is already the provider default.
It was included explicitly to make the configuration self-documenting.

### 4. Why Organisations Create Multiple VPCs

- Network isolation.
- Production and development environment separation.
- Security boundary management.
- Workload segmentation.
- Independent infrastructure administration.
- Address-space planning.

When future connectivity between VPCs is anticipated, overlapping CIDR ranges
should be avoided. Overlapping address spaces can prevent straightforward peering,
routing or hybrid connectivity without network address translation or
re-addressing.

This is directly relevant to the previous `10.0.0.0/16` VPC and today's
`192.168.0.0/24` VPC. They do not overlap, which would make future interconnection
easier than if both used the same range.

### 5. Understanding Terraform Plan Attributes

The plan exposes the following attribute set. The table explains each attribute;
computed values that were not displayed after provisioning are not invented.

| Attribute | Explanation |
|---|---|
| `arn` | Full Amazon Resource Name identifying the VPC |
| `cidr_block` | Primary IPv4 address range |
| `default_network_acl_id` | Identifier of the automatically created default network ACL |
| `default_route_table_id` | Identifier of the original route table |
| `default_security_group_id` | Identifier of the default security group |
| `dhcp_options_id` | Identifier of the associated DHCP options set |
| `enable_dns_hostnames` | Controls relevant AWS DNS hostname behaviour |
| `enable_dns_support` | Enables Amazon-provided DNS resolution |
| `enable_network_address_usage_metrics` | Enables relevant VPC network address usage monitoring |
| `id` | AWS-generated VPC identifier |
| `instance_tenancy` | Default EC2 hardware tenancy setting |
| `ipv6_association_id` | Identifier of an IPv6 CIDR association, if present |
| `ipv6_cidr_block` | Associated IPv6 network range, if present |
| `ipv6_cidr_block_network_border_group` | Applicable IPv6 network advertisement location group |
| `main_route_table_id` | Identifier of the currently designated main route table |
| `owner_id` | AWS account owning the resource |
| `tags` | Explicit resource-level tags |
| `tags_all` | Combined resource-level and provider default tags |

The presence of IPv6-related attributes does not mean that an IPv6 CIDR block was
allocated. They are part of the resource schema and may be empty or `null` when
IPv6 is not requested.

### 6. Amazon Resource Name — ARN

An ARN is a standard AWS resource identification format.

Illustrative example:

```text
arn:aws:ec2:us-east-1:123456789012:vpc/vpc-0123456789abcdef0
```

| Component | Example | Meaning |
|---|---|---|
| ARN prefix | `arn` | Identifies the string as an ARN. |
| Partition | `aws` | AWS commercial partition. |
| Service namespace | `ec2` | AWS service that owns the resource. |
| Region | `us-east-1` | Region containing the resource. |
| Account identifier | `123456789012` | Illustrative owning account. |
| Resource type | `vpc` | Resource type within the service. |
| Resource identifier | `vpc-0123456789abcdef0` | Illustrative unique resource identifier. |

ARNs are useful for IAM policies, infrastructure automation and unambiguous resource
identification across services.

| Identifier | Example |
|---|---|
| Name tag | `datacenter-vpc` |
| Terraform resource address | `aws_vpc.datacenter-vpc` |
| AWS resource ID | `vpc-0123456789abcdef0` |
| ARN | `arn:aws:ec2:us-east-1:123456789012:vpc/vpc-0123456789abcdef0` |

All identifiers in this section are illustrative.

### 7. IPv4 vs IPv6

| Property | IPv4 | IPv6 |
|---|---|---|
| Address length | 32 bits | 128 bits |
| Representation | Dotted decimal | Hexadecimal |
| Example | `192.168.0.10` | `2001:db8::10` |
| Address capacity | Approximately 4.29 billion | Approximately 3.4 × 10^38 |

IPv6 was introduced to address the exhaustion of the 32-bit IPv4 address space and
to provide a vastly larger address pool, simplified header structure and improved
support for modern networking.

Displaying IPv6-related Terraform attributes does not mean that an IPv6 CIDR block
was allocated. Today's VPC was IPv4-only.

### 8. Association IDs and Network Border Groups

An association ID identifies a relationship between AWS resources or allocated
network properties. For example, an IPv6 association ID identifies the association
between a VPC and an IPv6 CIDR block.

A network border group represents a group of AWS locations from which applicable IP
addresses are advertised.

These were supplementary concepts and were not explicitly configured. The VPC
created today did not request IPv6, so no IPv6 association or border group was
part of the implementation.

### 9. Automatically Created VPC Networking Components

Creating a VPC automatically creates certain networking components and associates
relevant DHCP options:

- Default network ACL.
- Default route table.
- Main route table.
- Default security group.
- DHCP options association.

A custom VPC does not automatically include the EC2 instances, additional subnets
or internet gateway that might be needed for an application deployment. Those
resources must be created or associated separately.

### 10. Route Tables

A route table determines where network traffic is directed based on destination
addresses.

Illustrative initial route:

| Destination | Target |
|---|---|
| `192.168.0.0/24` | `local` |

Illustrative internet access route:

| Destination | Target |
|---|---|
| `192.168.0.0/24` | `local` |
| `0.0.0.0/0` | Internet gateway |

The `local` route allows resources within the VPC to reach each other. The internet
gateway route is an illustrative future configuration. No internet gateway was
created or attached during the assignment.

### 11. Default Route Table vs Main Route Table

| Attribute | Purpose |
|---|---|
| `default_route_table_id` | Identifies the original route table |
| `main_route_table_id` | Identifies the route table currently designated as main |

Initially, both normally refer to the same route table. Subnets without explicit
route table associations use the main route table.

The distinction matters when the main designation is changed. The original default
route table can still exist even if it is no longer the main route table.

### 12. Security Groups vs Network ACLs

| Feature | Security group | Network ACL |
|---|---|---|
| Security boundary | Resource/network interface | Subnet |
| Allow rules | Supported | Supported |
| Explicit deny rules | Not supported | Supported |
| Connection tracking | Stateful | Stateless |
| Rule evaluation | Applicable rules evaluated collectively | Numbered rules evaluated in order |
| Default behaviour | Restricted inbound, allowed outbound | Default ACL allows inbound and outbound traffic |

The default security group normally permits inbound access from resources associated
with that same group. This is why a newly created VPC does not automatically expose
its resources to arbitrary external traffic.

Network ACLs add a subnet-level control layer. Because they are stateless, return
traffic must be explicitly allowed by the applicable rules.

### 13. Stateful vs Stateless Firewalls

A stateful firewall tracks connections and permits corresponding response traffic
automatically. A stateless firewall evaluates inbound and outbound traffic
independently.

Consider an EC2 instance that sends a request to another server:

1. The outbound request is permitted by the security group.
2. The response traffic is automatically permitted because the connection is
   tracked.
3. A network ACL must permit both the outbound request and the inbound response
   through separate rule evaluation.

Security groups and network ACLs can therefore contribute to defence in depth.
They operate at different layers and have different state behaviour.

### 14. DHCP

DHCP stands for Dynamic Host Configuration Protocol. It enables devices to receive
network configuration automatically.

In AWS, DHCP options can supply information such as:

- DNS server addresses.
- Domain names.
- NTP server addresses where configured.
- Relevant NetBIOS settings where applicable.

The `dhcp_options_id` attribute identifies the DHCP options set associated with the
VPC. A newly created VPC normally uses the default DHCP options set.

### 15. DNS Fundamentals

DNS stands for Domain Name System. It resolves human-readable names into IP
addresses and provides other types of network records.

Illustrative process:

```text
Client requests example.com
        ↓
DNS resolver resolves the name
        ↓
IP address returned
        ↓
Client connects to the destination
```

This is the same general mechanism used when accessing Linux servers by hostname:

```bash
ssh steve@stapp02
```

Hostname resolution may use DNS or other mechanisms such as `/etc/hosts`. The SSH
example is illustrative and does not imply that the hostname resolution path was
examined during this assignment.

### 16. DNS Support vs DNS Hostnames

| Attribute | Purpose |
|---|---|
| `enable_dns_support` | Enables DNS resolution through the Amazon-provided resolver |
| `enable_dns_hostnames` | Controls AWS DNS hostname behaviour, including public DNS hostnames for eligible instances |

Both attributes are required for certain private DNS capabilities.

Illustrative configuration:

```hcl
enable_dns_support   = true
enable_dns_hostnames = true
```

The actual plan explicitly displayed DNS support as true. The final value of DNS
hostnames was not independently inspected. These arguments were not added to the
actual implementation; the example is reference-only.

### 17. Network Address Usage Metrics

AWS Network Address Usage monitoring helps organisations monitor relevant VPC
networking resource usage and identify infrastructure growth.

It relates to:

- Network monitoring.
- CloudWatch.
- Resource utilisation.
- Infrastructure capacity planning.
- Service quotas.

NAU is not simply a count of allocated IPv4 addresses. It accounts for the network
address usage that AWS measures for the relevant VPC design. The actual final
monitoring setting was not independently verified.

### 18. Instance Tenancy

The implemented configuration explicitly specified:

```hcl
instance_tenancy = "default"
```

| Tenancy | Meaning |
|---|---|
| `default` | Instances can use shared physical hardware with logical isolation. |
| `dedicated` | Instances use physical hardware dedicated to the relevant account. |

`default` is also the provider default. Dedicated tenancy generally introduces
additional cost and is used only when a workload or compliance requirement demands
it.

### 19. Resource Tags vs All Tags

The actual plan displayed:

```hcl
tags = {
  "Name" = "datacenter-vpc"
}

tags_all = {
  "Name" = "datacenter-vpc"
}
```

`tags` represents resource-specific tags. `tags_all` includes applicable
provider-level default tags in addition to resource-specific tags.

Illustrative provider configuration:

```hcl
provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Environment = "Development"
      Company     = "Nautilus"
    }
  }
}
```

Illustrative combined tags:

```hcl
tags_all = {
  Name        = "datacenter-vpc"
  Environment = "Development"
  Company     = "Nautilus"
}
```

This is a reference example only. It was not part of the executable assignment
configuration. Because no provider default tags were captured for this assignment,
`tags` and `tags_all` matched.

### 20. Terraform Computed Attributes

The marker:

```text
(known after apply)
```

means that some attributes cannot be determined before provisioning. Terraform can
determine these values during apply when the provider returns resource information.

Examples include:

- Resource IDs.
- ARNs.
- Automatically created resource identifiers.
- Other computed attributes.

An attribute displayed as unknown does not guarantee that it will have a non-empty
value after provisioning. An optional attribute may resolve to `null` or a default.

The distinction is:

| Kind | Meaning |
|---|---|
| Explicit argument | A value supplied in configuration. |
| Default value | A value applied by the provider when the argument is omitted. |
| Computed attribute | A value determined or returned during provisioning. |

### 21. Terraform Implicit Dependencies

Illustrative configuration:

```hcl
resource "aws_subnet" "application" {
  vpc_id     = aws_vpc.datacenter-vpc.id
  cidr_block = "192.168.0.0/26"
}
```

Terraform identifies that the subnet depends on the VPC ID. It therefore provisions
the VPC before the dependent subnet.

This is an implicit dependency derived from a resource reference. Terraform builds
a dependency graph and uses it to order operations.

This subnet was not implemented during the assignment.

### 22. Terraform State Inspection

| Command | Purpose |
|---|---|
| `terraform state list` | Lists tracked resource addresses |
| `terraform state show` | Displays recorded attributes of a selected resource |
| `terraform show` | Displays state or saved plan information |
| `terraform plan` | Previews proposed infrastructure changes |
| `terraform apply` | Implements infrastructure changes |

`terraform state list` does not show every resource in the AWS account. It shows
the resources tracked in the relevant Terraform state.

`terraform state show` is read-only and displays recorded state rather than
necessarily querying live AWS infrastructure. This is why a successful
`state list` confirms resource tracking but not every live attribute.

## Verification Summary

| Requirement | Result |
|---|---|
| VPC name | `datacenter-vpc` |
| CIDR block | `192.168.0.0/24` |
| Total IPv4 addresses | 256 |
| Resource type | `aws_vpc` |
| Resource address | `aws_vpc.datacenter-vpc` |
| Required region | `us-east-1` |
| Region independently verified from today's screenshot | No |
| Resources added | 1 |
| Resources changed | 0 |
| Resources destroyed | 0 |
| State verification | Confirmed |
| Official KodeKloud assessment | Not independently confirmed |

## Key Takeaways

- A specified CIDR block is a business requirement, not an engineering preference.
- A `/24` IPv4 VPC contains 256 total addresses, not 256 usable EC2 addresses.
- Subnets must be equal to or smaller than the VPC address space.
- Non-overlapping VPC ranges make future peering and hybrid connectivity easier.
- Terraform arguments configure a resource, while attributes describe it.
- `tags` contains resource-specific tags; `tags_all` includes provider defaults.
- `(known after apply)` indicates a value that is resolved during provisioning.
- Resource references create implicit dependencies and therefore execution order.
- `terraform state list` confirms tracking, not every live resource attribute.
- A successful apply should be distinguished from an official platform assessment.

## Skills Acquired

- Terraform infrastructure provisioning.
- AWS network configuration.
- IPv4 CIDR planning.
- VPC architecture.
- Terraform plan interpretation.
- Resource identification and ARNs.
- AWS route table fundamentals.
- Network ACLs.
- Stateful and stateless firewalls.
- DNS fundamentals.
- DHCP fundamentals.
- AWS network monitoring concepts.
- Terraform computed attributes.
- Provider-level tagging.
- Resource dependencies.
- Terraform state inspection.

## Potential CV Achievement

Provisioned AWS VPC infrastructure using Terraform with specified IPv4 CIDR
requirements, interpreting resource plans, validating infrastructure creation and
developing practical knowledge of AWS network security and configuration
components.

## Related References

- [Terraform Fundamentals](../../resources/terraform-fundamentals.md)
- [Networking Fundamentals](../../resources/networking-fundamentals.md)
- [AWS Fundamentals](../../resources/aws-fundamentals.md)
- [Terraform Learning Track](../README.md)
- [Main Portfolio README](../../README.md)
