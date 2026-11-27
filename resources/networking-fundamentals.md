# Networking Fundamentals

A cumulative reference of networking concepts used across assignments, including
Linux networking and AWS cloud networking. Detailed walkthroughs live in the
individual assignment READMEs.

## IPv4 Addressing

An IPv4 address is 32 bits long, divided into four octets of eight bits each. Each
octet is written in decimal and ranges from 0 to 255.

```text
10.0.0.0
```

The total number of addresses in a network is:

```text
Total addresses = 2^(32 - CIDR prefix)
```

## CIDR Notation and Subnet Masks

CIDR notation expresses a network as an address followed by a prefix length, such
as `10.0.0.0/16`. The prefix specifies how many leading bits identify the network;
the remaining bits identify hosts within that network.

| CIDR | Subnet mask | Total IPv4 addresses |
|---|---|---|
| /16 | 255.255.0.0 | 65,536 |
| /20 | 255.255.240.0 | 4,096 |
| /24 | 255.255.255.0 | 256 |
| /28 | 255.255.255.240 | 16 |

AWS IPv4 VPC CIDR blocks generally support prefixes between `/16` and `/28`.

## Subnet Calculations

For a parent VPC prefix and a chosen subnet prefix:

```text
Number of equal-sized subnets = 2^(Subnet prefix - VPC prefix)
Addresses per subnet          = 2^(32 - Subnet prefix)
```

For a `/16` VPC:

| Subnet prefix | Possible subnets | Addresses per subnet |
|---|---:|---:|
| /17 | 2 | 32,768 |
| /20 | 16 | 4,096 |
| /24 | 256 | 256 |
| /28 | 4,096 | 16 |

For prefixes from `/17` to `/24`, the third-octet increment is:

```text
Third octet increment = 2^(24 - CIDR prefix)
```

A `/20` therefore increments by 16:

```text
10.0.0.0/20
10.0.16.0/20
10.0.32.0/20
10.0.48.0/20
```

These are theoretical address-space capacities; AWS quotas may impose additional
limits. Subnets must fall within the VPC range, avoid overlap and use correctly
aligned network addresses.

## IP Address Allocation

The standard private IPv4 ranges are:

| CIDR | Address range |
|---|---|
| 10.0.0.0/8 | 10.0.0.0 – 10.255.255.255 |
| 172.16.0.0/12 | 172.16.0.0 – 172.31.255.255 |
| 192.168.0.0/16 | 192.168.0.0 – 192.168.255.255 |

`10.0.0.0/16` belongs to the private `10.0.0.0/8` range.

AWS reserves five IPv4 addresses within each standard subnet. Address counts are
therefore total capacity, not the number of usable EC2 addresses.

## Ports and Protocols

_To be populated as assignments are completed._

## Network Segmentation

A VPC is a logically isolated virtual network that defines the parent address
space. A subnet is a smaller network within a VPC and resides in a single
Availability Zone.

| VPC | Subnet |
|---|---|
| Defines the parent virtual network. | Defines a smaller network within a VPC. |
| Can span multiple Availability Zones within a region. | Resides within a single Availability Zone. |
| Contains the overall network address space. | Uses a portion of the VPC's address space. |

Segmentation is implemented with subnets, route tables, internet gateways, network
ACLs and security groups. Creating a VPC alone does not create servers or make
resources reachable from the internet.

## Related Assignments

- [Terraform Day 03 — Create an AWS VPC Using Terraform](../terraform/day-03/README.md)
