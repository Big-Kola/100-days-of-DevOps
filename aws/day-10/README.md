# Day 10 — Elastic IP Allocation and Association

- **Date:** 4 December 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** AWS
- **Day:** 10
- **Status:** Replacement Elastic IP allocated and associated successfully; the original assessment requirement was not confirmed because the original allocation was unavailable.

## Business Scenario

The Nautilus DevOps team runs an EC2 instance named `nautilus-ec2` in the
`us-east-1` region. The instance needs a stable public IPv4 address that survives
a stop and start cycle. An automatically assigned public IPv4 address is not
suitable for that requirement because it can change when the instance is stopped
and started.

The team uses an Elastic IP address named `nautilus-ec2-eip` as the stable public
endpoint. The assignment was to associate that Elastic IP with the existing
`nautilus-ec2` instance without rebuilding or reconfiguring the instance.

## Task Objective

Associate the Elastic IP named `nautilus-ec2-eip` with the existing
`nautilus-ec2` EC2 instance in the `us-east-1` region.

## Task Requirements

| Requirement | Value |
|---|---|
| AWS service | Amazon EC2 |
| Region | `us-east-1` |
| Elastic IP name tag | `nautilus-ec2-eip` |
| Target instance name | `nautilus-ec2` |
| Resource type | EC2 instance |
| Required operation | Associate the Elastic IP with the instance |
| Instance replacement | Not required |

The task did not require a new instance, a new subnet, a changed security group or
an application deployment. It required a network-addressing association between an
existing Elastic IP and an existing instance.

## Task Interpretation

An Elastic IP is a static public IPv4 address allocated to an AWS account. It can
be associated with an instance or a network interface and can be moved between
resources. The association is the step that connects the allocated address to the
target resource.

The intended workflow was therefore:

1. Locate the existing Elastic IP.
2. Select the existing EC2 instance as the association target.
3. Confirm the instance and its private IPv4 address.
4. Complete the association.
5. Verify the address is associated with the intended instance and that the
   instance remains healthy.

The initial console attempt failed because the selected allocation was no longer
available. A replacement Elastic IP was then allocated and associated. This
document distinguishes the successful replacement association from the original
assessment requirement, which was not independently confirmed.

## Initial Implementation

The first attempt was performed through the AWS Management Console.

1. Navigated to **EC2**.
2. Opened **Elastic IP addresses**.
3. Selected the existing Elastic IP.
4. Selected **Associate Elastic IP address**.
5. Chose **Instance** as the resource type.
6. Selected `nautilus-ec2`.
7. Selected its private IPv4 address.
8. Left reassociation disabled.
9. Attempted the association.

### Troubleshooting

The association failed with:

```text
InvalidAllocationID.NotFound
```

AWS reported that the selected allocation ID did not exist. After the Elastic IP
page was refreshed, the existing allocation was no longer visible.

The exact root cause was not established. Possible explanations include an
allocation that had been released, a stale console view, a lab environment reset
or an inconsistency in the supplied environment. This documentation does not
claim that the original Elastic IP was deliberately deleted, because that was not
observed.

The important diagnostic lesson is that an Elastic IP is referenced by an
allocation identifier, not only by its displayed address or name tag. If the
allocation no longer exists, an association request that references the old
identifier cannot succeed.

### Resolution

A replacement Elastic IP was allocated with:

| Setting | Value |
|---|---|
| Address pool | Amazon's IPv4 address pool |
| Network border group | `us-east-1` |
| Name tag | `nautilus-ec2-eip` |

The replacement Elastic IP was associated with the existing `nautilus-ec2`
instance. The AWS Console displayed a successful association notification.

This resolved the immediate objective of giving the instance a static public IPv4
address. It did not recreate the original allocation or prove that the original
assessment check had passed.

## Association Verification

| Check | Result |
|---|---|
| Elastic IP associated | Confirmed by console notification |
| Association target | `nautilus-ec2` |
| Instance state | Running |
| Instance status checks | 2/2 passed |
| Private IPv4 address | Unchanged |
| Public address stability across stop/start | Not tested |
| Original assessment requirement | Not confirmed |
| Official KodeKloud assessment | Not independently captured |

The console confirmation establishes that the replacement address was associated
with the intended instance. It does not prove that the application is reachable
from the internet, that the security group permits the required traffic or that
the original assessment expected the replacement allocation.

The instance remained running and its private IPv4 address was unchanged. This is
consistent with an Elastic IP association, which changes the public addressing
mapping rather than the instance's private address.

## Architecture

```mermaid
flowchart TD
    A["Internet client"] --> B["Elastic public IPv4 address"]
    B --> C["Internet Gateway"]
    C --> D["EC2 Elastic Network Interface"]
    D --> E["Private IPv4 address"]
    E --> F["Application"]
```

The diagram is a logical path, not a guarantee of connectivity. Traffic also
depends on:

- A route table entry directing internet-bound traffic to an internet gateway.
- An internet gateway attached to the VPC.
- Security group rules permitting the required inbound and outbound traffic.
- Network ACL rules permitting the traffic at the subnet boundary.
- The instance having a public address or an Elastic IP association.
- The operating system firewall and the application listening on the expected
  port.

An Elastic IP provides a stable public address. It does not, by itself, make an
application available.

## Technical Concepts and Knowledge Gained

### 1. Elastic IP Addresses

An Elastic IP address is a static, public IPv4 address allocated to an AWS
account for use with AWS resources in a region. It is designed to be reassociated
between resources without changing the address that clients use.

Key properties:

- It is allocated to the account rather than permanently bound to one instance.
- It can be associated with an instance or a network interface.
- It can be disassociated and reassociated.
- It can be released when no longer needed.
- It is regional in scope.

An Elastic IP is not the same as the automatically assigned public IPv4 address
that an EC2 instance may receive at launch.

### 2. Static versus Automatically Assigned Public IPv4 Addresses

| Property | Automatically assigned public IPv4 | Elastic IP |
|---|---|---|
| Allocation | Assigned by AWS as part of instance networking | Explicitly allocated to the account |
| Persistence across stop/start | Normally changes | Retained while associated |
| Reassociation | Not designed for moving between instances | Designed to move between resources |
| Release | Released with the instance lifecycle | Explicitly released by the account |
| Use case | General outbound connectivity | Stable endpoint, allow-listing, DNS |

An automatically assigned public address is convenient but not stable. An Elastic
IP is appropriate when a client, DNS record, firewall allow-list or partner
integration depends on a fixed address.

### 3. Allocation, Association, Disassociation, Reassociation and Release

| Operation | Meaning |
|---|---|
| Allocate | Reserve an Elastic IP for the account. |
| Associate | Map the Elastic IP to an instance or network interface. |
| Disassociate | Remove the mapping while retaining the allocation. |
| Reassociate | Move the mapping to another resource. |
| Release | Return the allocation to AWS so it is no longer reserved. |

These are distinct lifecycle operations. An allocated but unassociated Elastic IP
still belongs to the account. Releasing it gives up the address and may make it
unavailable for reallocation.

### 4. Allocation ID versus Association ID

An **allocation ID** identifies the Elastic IP allocation itself. It is the
identifier used when managing the address, for example when associating or
releasing it.

An **association ID** identifies a particular association between an Elastic IP
and a resource. Disassociating or reassociating the address changes the
association, while the allocation can remain.

The `InvalidAllocationID.NotFound` error referred to the allocation identifier. It
did not mean that the instance identifier was wrong or that the instance was
missing.

Illustrative forms are shown below. These are placeholders, not the identifiers
used in the lab:

```text
Allocation ID:  eipalloc-xxxxxxxxxxxxxxxxx
Association ID: eipassoc-xxxxxxxxxxxxxxxxx
Instance ID:    i-xxxxxxxxxxxxxxxxx
```

### 5. EC2 Instance Identifiers

An EC2 instance ID is the unique identifier for an instance within a region. It
is different from:

- The instance **Name** tag, which is a human-readable label.
- The private IPv4 address.
- The public IPv4 address.
- The Elastic IP allocation ID.
- The network interface ID.

The console makes these values visible in different places, and confusing them can
lead to operating on the wrong resource. The assignment used the Name tag to
locate the instance, but AWS APIs operate on the instance ID.

### 6. Elastic Network Interfaces

An Elastic Network Interface (ENI) is a virtual network interface attached to an
instance. It carries private IPv4 addresses, optional IPv6 addresses, security
groups and a MAC address.

An Elastic IP is associated with a network interface, often the instance's primary
interface. This is why the Elastic IP mapping can survive some instance-level
changes while the private address remains stable.

A secondary ENI can be detached and attached to another instance in the same
Availability Zone, which is one way to move network identity between instances.
That is an advanced pattern and was not part of this assignment.

### 7. Public versus Private IP Addresses

| Property | Private IPv4 | Public IPv4 |
|---|---|---|
| Scope | Reachable within the VPC and connected private networks | Reachable from the internet where routing and security allow |
| Assignment | From the subnet CIDR range | From AWS public addressing |
| Stability | Usually retained for the instance lifetime | Automatic address can change; Elastic IP is stable |
| Typical use | Internal communication | External clients and integrations |

The instance's private IPv4 address is used for communication inside the VPC. The
public address or Elastic IP is translated to the private address by AWS
networking.

### 8. Public Address Behaviour during Stop and Start

For a standard EC2 instance with an automatically assigned public IPv4 address:

- The address is normally released when the instance is stopped.
- A different address may be assigned when the instance is started again.
- A reboot does not normally change the address, because the instance is not
  stopped.

An associated Elastic IP remains the stable public address across stop and start.
This is why it is used for services that must keep a consistent public endpoint.

### 9. Internet Gateways

An internet gateway is a horizontally scaled, redundant VPC component that allows
communication between a VPC and the internet. A route table must direct
internet-bound traffic to the gateway, and the gateway must be attached to the
VPC.

An Elastic IP does not create an internet gateway and does not add a route. It
provides an address; the gateway and route table provide the path.

### 10. NAT and Public-to-Private Address Translation

Network Address Translation (NAT) maps addresses between different network
scopes. In AWS, the public address or Elastic IP is translated to the instance's
private address for traffic entering the VPC, and outbound traffic is translated
back to the public address.

| Direction | Translation |
|---|---|
| Inbound | Destination public IPv4 or Elastic IP to private IPv4 |
| Outbound | Source private IPv4 to public IPv4 or Elastic IP |

A NAT gateway is a separate service used to give private-subnet resources
outbound internet access without assigning them public addresses. A NAT gateway
is not the same as the address translation that occurs for a public IPv4 address.

### 11. Security Groups, Network ACLs and Route Tables

These controls operate at different layers and all matter:

| Control | Scope | Statefulness |
|---|---|---|
| Security group | Resource or network interface | Stateful |
| Network ACL | Subnet | Stateless |
| Route table | Subnet or gateway routing | Not a firewall |

A security group must allow the required inbound traffic, such as HTTP or HTTPS,
for an internet client to reach the application. The network ACL must also permit
the traffic in both directions. The route table must send internet-bound traffic
to the internet gateway.

A correct Elastic IP association with a restrictive security group will still
produce an unreachable application. Conversely, an open security group will not
help if the instance has no public address or no route to the internet.

### 12. Why an Elastic IP Alone Does Not Guarantee Connectivity

An Elastic IP provides addressing. Availability also requires:

- Routing to and from the internet.
- An attached internet gateway.
- Permitted security group and network ACL rules.
- An operating system firewall that permits the traffic.
- An application listening on the expected address and port.
- A healthy instance and operating system.
- Correct DNS records, if clients use a hostname.

Each layer can fail independently. The association is necessary but not
sufficient.

### 13. Why a Fixed Public IP Is Not a Complete High-Availability Solution

An Elastic IP can be reassociated during recovery, but the reassociation is not
instantaneous and does not by itself keep the application running. A single
instance with a fixed address remains a single point of failure.

High availability normally requires:

- Multiple instances across Availability Zones.
- A load balancer or another traffic distribution mechanism.
- Health checks and automatic failover.
- A shared or replicated data layer.
- Monitoring and tested recovery procedures.

An Elastic IP is useful for a stable endpoint and for some failover patterns, but
it is not a substitute for a resilient architecture.

### 14. Public IPv4 Address Billing and Release Hygiene

AWS charges for public IPv4 addresses in many configurations, including Elastic
IPs that are allocated but not associated with a running resource. Charges and
exact rules can change, so current pricing should be checked against official AWS
documentation.

Operational hygiene:

- Release Elastic IPs that are no longer needed.
- Review unattached allocations regularly.
- Tag allocations with owner and purpose.
- Include public addressing in cost reviews.
- Avoid leaving test allocations in place after a lab.

## Networking Fundamentals

This task prompted a wider revision of IPv4 and IPv6 addressing.

### IPv4

- IPv4 uses 32-bit addresses.
- An address is written as four octets separated by dots.
- Each octet is eight bits and ranges from 0 to 255 in decimal.
- The same address can be represented in binary.

```text
Decimal: 192.0.2.25   (TEST-NET-1 documentation address)
Binary:  11000000.00000000.00000010.00011001
```

The theoretical address space is:

```text
2^32 = 4,294,967,296 addresses
```

That is approximately 4.29 billion addresses.

#### Private IPv4 ranges

| CIDR | Range | Typical use |
|---|---|---|
| `10.0.0.0/8` | `10.0.0.0` – `10.255.255.255` | Large private networks |
| `172.16.0.0/12` | `172.16.0.0` – `172.31.255.255` | Medium private networks |
| `192.168.0.0/16` | `192.168.0.0` – `192.168.255.255` | Home and small office networks |

These ranges are defined for private use and are not routed on the public
internet. AWS VPCs commonly use private ranges, with public addresses provided
through Elastic IPs, NAT or load balancers.

#### Public IPv4 addresses

A public IPv4 address is globally unique and routable on the public internet,
subject to routing and policy. Public addresses are a finite shared resource.

#### IPv4 address exhaustion

The 32-bit address space is insufficient for the number of internet-connected
devices. The last top-level IPv4 allocations were made in the 2010s, and address
transfers and recycling now supplement the remaining pools. IPv6 was developed to
address this long-term shortage.

#### NAT and PAT

NAT translates addresses between networks. Port Address Translation (PAT), also
called NAT overload, allows many internal clients to share one public address by
tracking source ports.

| Technology | What it translates |
|---|---|
| NAT | IP addresses, often one-to-one |
| PAT | IP addresses and source ports, often many-to-one |

NAT and PAT delay address exhaustion but do not replace IPv6.

### IPv6

- IPv6 uses 128-bit addresses.
- The full representation has eight groups of hexadecimal digits separated by
  colons.
- Each group represents 16 bits.

```text
2001:0db8:1234:ab00:0000:0000:0000:0001
```

The theoretical address space is:

```text
2^128 ≈ 340 undecillion addresses
```

That is approximately 340,282,366,920,938,463,463,374,607,431,768,211,456
addresses.

#### Leading-zero omission

Leading zeros within a group may be omitted.

```text
0db8 → db8
0001 → 1
```

#### Double-colon abbreviation

One consecutive run of zero groups may be replaced by `::`. The abbreviation may
appear only once in an address, because otherwise the full address would be
ambiguous.

```text
Full:        2001:0db8:1234:ab00:0000:0000:0000:0001
Compressed:  2001:db8:1234:ab00::1
```

#### IPv6 address types

| Type | Purpose |
|---|---|
| Global unicast | Globally routable addresses, similar in role to public IPv4. |
| Unique local | Private-use addresses, conceptually similar to private IPv4. |
| Link-local | Valid only on a single link; commonly used for neighbour discovery. |
| Multicast | Delivered to a group of interested receivers. |
| Anycast | Delivered to one of several nodes sharing an address. |

The documentation prefix `2001:db8::/32` is reserved for examples and should not
be used as a real allocation.

#### Dual-stack networking

A dual-stack network runs IPv4 and IPv6 concurrently. Applications can listen on
both protocols, and DNS can return both address families. Dual-stack does not
mean that every component is automatically configured; interfaces, routes,
security rules and application bindings must support IPv6.

This connects to the earlier Terraform dual-stack VPC exercise, where a VPC was
configured with both IPv4 and an Amazon-provided IPv6 CIDR. Supporting IPv6 on the
VPC did not automatically configure instances, routes or security rules for IPv6.

#### IPv4 broadcast versus IPv6 multicast

IPv4 supports broadcast, where a packet is delivered to every host on a subnet.
IPv6 does not use broadcast in the same way. It uses multicast to deliver traffic
to a group of interested receivers, along with solicited-node multicast for
neighbour discovery.

### Why IPv4 and IPv6 Are Named after Protocol Versions

The names refer to the version field in the IP header, not to the number of
address segments.

- IPv4 is version 4 of the Internet Protocol.
- IPv6 is version 6 of the Internet Protocol.

IPv5 was not a successor to IPv4. It was associated with the experimental
Internet Stream Protocol (ST), which was intended for streaming and real-time
traffic but was not adopted as a general replacement for IPv4. This is why the
next widely deployed version after IPv4 was numbered 6.

## Infrastructure as Code Connection

Terraform can manage both parts of this workflow conceptually:

| Terraform resource | Responsibility |
|---|---|
| `aws_eip` | Allocates an Elastic IP address. |
| `aws_eip_association` | Associates an Elastic IP with an instance or network interface. |

The resources are separate because allocation and association are separate
lifecycle operations. This mirrors the console workflow, where an address can
exist without being associated.

Terraform was **not** used to implement today's AWS task. The association was
performed through the AWS Management Console. The Terraform relationship is
recorded as a conceptual connection to the Infrastructure as Code track and as a
possible future implementation.

## Production Considerations

The following are proposed improvements, not features implemented during today's
lab.

### Elastic IP Lifecycle Management

Tag every allocation with an owner, environment and purpose. Review unattached
addresses regularly and release those that are no longer needed. An Elastic IP
that is allocated but unused can still incur charges and represents an unnecessary
public resource.

### Least-Privilege IAM

Restrict who may allocate, associate, disassociate and release Elastic IPs.
Separate permissions for allocation and association where practical, and audit
changes through AWS CloudTrail.

### Avoid Unnecessary Public Exposure

Use an Elastic IP only when a stable public address is genuinely required. For many
applications, a load balancer, reverse proxy or private connectivity is a better
design. A public address increases the exposed attack surface.

### Prefer Resilient Endpoints

For production availability, place the application behind a load balancer or use
DNS-based failover rather than relying on a single instance with a fixed address.
An Elastic IP can support a stable endpoint, but it does not provide redundancy.

### Security Group and Network ACL Review

Permit only the required ports and source ranges. Review security groups and
network ACLs together, and remember that a security group is stateful while a
network ACL is stateless.

### DNS and Change Management

If clients use a DNS name, plan how the record maps to the Elastic IP and how it
will be updated during failover or migration. Record the intended association as
part of change management rather than relying on console history.

### Infrastructure as Code

Manage Elastic IP allocation and association through Terraform or another IaC tool
where possible. This makes the relationship reviewable, repeatable and recoverable.
State files and provider credentials must be protected.

### IPv6 Adoption

Consider dual-stack or IPv6-only designs where supported. IPv6 avoids the scarcity
of public IPv4 addresses, but it requires interface addressing, routes, security
rules and application support.

### Monitoring and Cost Review

Monitor the instance, its network interfaces and the application endpoint. Include
public IPv4 addressing in cost reviews and verify current AWS pricing, because
billing rules can change.

## Verification Summary

| Requirement | Result |
|---|---|
| Correct region | `us-east-1` |
| Correct target instance | `nautilus-ec2` |
| Original Elastic IP available | No |
| Original association completed | No |
| Replacement Elastic IP allocated | Confirmed |
| Replacement Elastic IP associated | Confirmed by console notification |
| Instance remained running | Confirmed |
| Instance status checks | 2/2 passed |
| Private IPv4 address unchanged | Confirmed |
| Public reachability tested | Not tested |
| Stop/start address persistence tested | Not tested |
| Official KodeKloud assessment | Not independently captured |

## Key Takeaways

- An Elastic IP is a static public IPv4 address allocated to an account and
  associated with a resource.
- Allocation and association are separate operations with different identifiers.
- An automatically assigned public IPv4 address can change after stop and start;
  an Elastic IP provides a stable endpoint.
- A successful association does not prove internet connectivity or application
  availability.
- Routing, internet gateway, security groups, network ACLs and the application
  all participate in reachability.
- A fixed public address is not a high-availability design.
- `InvalidAllocationID.NotFound` indicated that the referenced allocation was not
  available; the exact cause was not established.
- Unused public IPv4 allocations should be reviewed and released to control cost.
- IPv4 and IPv6 are protocol versions; IPv5 was associated with an experimental
  stream protocol.

## Skills Acquired

- EC2 Elastic IP administration.
- Elastic IP allocation and association.
- AWS console troubleshooting.
- Interpretation of allocation-related API errors.
- EC2 networking fundamentals.
- Public and private IPv4 addressing.
- Elastic Network Interface awareness.
- Internet gateway, route table, security group and network ACL concepts.
- IPv4 and IPv6 addressing fundamentals.
- Dual-stack networking awareness.
- Public IPv4 cost awareness.
- Infrastructure as Code conceptual mapping.

## Potential CV Achievement

Configured static public IPv4 addressing for an AWS EC2 instance, investigated an
unavailable Elastic IP allocation, and successfully established a replacement
association while preserving the instance's private network configuration.

## Related References

- [AWS Fundamentals](../../resources/aws-fundamentals.md)
- [Networking Fundamentals](../../resources/networking-fundamentals.md)
- [AWS Day 06 — EC2 Instance Provisioning](../day-06/README.md)
- [AWS Day 07 — EC2 Instance Right-Sizing](../day-07/README.md)
- [AWS Day 08 — Enable EC2 Stop Protection](../day-08/README.md)
- [AWS Day 09 — Enable EC2 Termination Protection](../day-09/README.md)
- [Terraform Day 06 — Dual-Stack VPC with Amazon-Provided IPv6](../../terraform/day-06/README.md)
- [AWS Learning Track](../README.md)
- [Main Portfolio README](../../README.md)
- [Elastic IP addresses](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/elastic-ip-addresses-eip.html)
- [EC2 instance IP addressing](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/using-instance-addressing.html)
- [Elastic network interfaces](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/using-eni.html)
- [Internet gateways](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Internet_Gateway.html)
- [NAT gateways](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-nat-gateway.html)
- [Security groups](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-security-groups.html)
- [Network ACLs](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-network-acls.html)
- [Route tables](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Route_Tables.html)
- [VPC IP addressing](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-ip-addressing.html)
- [Terraform aws_eip](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eip)
- [Terraform aws_eip_association](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eip_association)
- [RFC 791 — Internet Protocol](https://datatracker.ietf.org/doc/html/rfc791)
- [RFC 1918 — Address Allocation for Private Internets](https://datatracker.ietf.org/doc/html/rfc1918)
- [RFC 8200 — Internet Protocol, Version 6](https://datatracker.ietf.org/doc/html/rfc8200)
