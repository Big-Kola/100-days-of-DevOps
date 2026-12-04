# Networking Fundamentals

A cumulative reference of networking concepts used across assignments, including
Linux networking and AWS cloud networking. Detailed walkthroughs live in the
individual assignment READMEs.

## IPv4 Addressing

An IPv4 address is 32 bits long, divided into four octets of eight bits each. Each
octet is written in decimal and ranges from 0 to 255.

```text
Decimal: 192.0.2.25   (TEST-NET-1 documentation address)
Binary:  11000000.00000000.00000010.00011001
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

### Public IPv4, exhaustion and NAT

The theoretical IPv4 address space is:

```text
2^32 = 4,294,967,296 addresses
```

That is approximately 4.29 billion addresses. The space is insufficient for the
number of internet-connected devices, so public IPv4 addresses are scarce and
allocations are now supplemented by transfers and recycling. IPv6 was developed as
the long-term replacement.

Public IPv4 addresses are globally routable, subject to routing and policy. Private
addresses are used inside networks and are translated to public addresses when
traffic leaves through a NAT device or gateway.

| Technology | Translation |
|---|---|
| NAT | Translates IP addresses, often one-to-one. |
| PAT | Translates addresses and source ports, allowing many clients to share one public address. |

NAT and PAT delay address exhaustion but do not provide the address space of IPv6.

### Elastic IP addresses

An Elastic IP is a static public IPv4 address allocated to an AWS account. It is
separate from the automatically assigned public IPv4 address of an EC2 instance,
which can change after a stop and start. An Elastic IP can be associated,
disassociated, reassociated and released.

An Elastic IP provides addressing, not connectivity. Internet access still requires
an attached internet gateway, a route to it, security group and network ACL rules,
an operating system firewall and an application listening on the expected port.

A fixed public address is not a high-availability design. Resilient applications
use multiple instances, health checks, load balancing and data replication.

## IPv6 Addressing and Dual-Stack Networks

IPv6 addresses are 128 bits long and are written as eight hexadecimal groups
separated by colons. Leading zeros within a group may be omitted, and one
consecutive run of zero groups may be compressed with `::`.

```text
2001:0db8:1234:ab00:0000:0000:0000:0000
2001:db8:1234:ab00::
```

The documentation prefix `2001:db8::/32` is reserved for illustrative examples.

The number of IPv6 addresses in a prefix is:

```text
Total IPv6 addresses = 2^(128 - prefix)
```

| Prefix | Total addresses |
|---|---|
| /56 | 2^72 = 4,722,366,482,869,645,213,696 |
| /64 | 2^64 = 18,446,744,073,709,551,616 |

A `/56` allocation can be divided into `/64` subnets:

```text
Number of /64 subnets = 2^(64 - 56) = 256
```

A dual-stack network supports IPv4 and IPv6 concurrently. In AWS, an
`aws_vpc` can request an Amazon-provided IPv6 CIDR with
`assign_generated_ipv6_cidr_block = true`. AWS allocates a `/56` prefix.

A dual-stack VPC does not automatically configure instances for IPv6. IPv6
subnets, interface addressing, routes, security group rules and network ACL rules
are also required.

The theoretical IPv6 address space is:

```text
2^128 ≈ 340 undecillion addresses
```

That is approximately 340,282,366,920,938,463,463,374,607,431,768,211,456
addresses.

| IPv6 address type | Purpose |
|---|---|
| Global unicast | Globally routable addresses, similar in role to public IPv4. |
| Unique local | Private-use addresses, conceptually similar to private IPv4. |
| Link-local | Valid only on a single link; used for neighbour discovery. |
| Multicast | Delivered to a group of interested receivers. |
| Anycast | Delivered to one of several nodes sharing an address. |

IPv4 supports broadcast, where a packet is delivered to every host on a subnet.
IPv6 does not use broadcast in the same way; it uses multicast to deliver traffic
to interested receivers, including solicited-node multicast for neighbour
discovery.

### Protocol versions

IPv4 and IPv6 are named after the version field in the IP header, not the number of
address segments. IPv4 is version 4 and IPv6 is version 6.

IPv5 was not a successor to IPv4. It was associated with the experimental Internet
Stream Protocol (ST), which was intended for streaming and real-time traffic but
was not adopted as a general replacement for IPv4. This is why the next widely
deployed version after IPv4 was numbered 6.

Related assignment: [AWS Day 10 — Elastic IP Allocation and Association](../aws/day-10/README.md).

## Ports and Protocols

An IP address identifies a network interface, while a TCP or UDP port identifies a
service endpoint on that interface. A listening socket waits for connection
attempts; an established connection represents an active conversation. A file
descriptor is the process-level handle for an open socket.

| Service | Default port |
|---|---:|
| SSH | 22 |
| HTTP | 80 |
| HTTPS | 443 |
| MariaDB/MySQL | 3306 |
| PostgreSQL | 5432 |

The building analogy is useful: the IP address is the building address and the
port is the door or office number. Reaching the building does not prove that the
correct office is open.

### Socket inspection

`ss -tlnp` displays TCP listening sockets, numerical addresses and associated
process information where permitted. `netstat` is an older alternative; `ss` is
generally preferred on current Linux systems.

Checking the owning process is more informative than checking only whether a port
number appears. Another process could bind the port without providing the expected
service.

| Bind address | Meaning |
|---|---|
| `127.0.0.1` | IPv4 loopback interface. |
| `0.0.0.0` | All available IPv4 interfaces. |
| Specific private IP | Selected interface address. |
| `::` | IPv6 wildcard address. |
| `*` | Wildcard representation that depends on the displayed socket. |

Listening on a wildcard address does not automatically permit unrestricted remote
access. Routing, firewall policy, security groups, authentication and
authorisation still apply.

Related assignment: [Linux Day 09 — MariaDB Service Troubleshooting and Recovery](../linux-devops/day-09/README.md).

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

## Availability Zones and Zonal Resources

A **region** is a geographic area containing multiple isolated Availability Zones.
An **Availability Zone** is one or more discrete data centres within a region.

An EBS volume is a zonal resource. A volume in `us-east-1a` cannot normally be
attached to an EC2 instance in `us-east-1b`. The volume can be recreated in another
Availability Zone from a snapshot.

## Route Tables

A route table determines where traffic is sent based on the destination address.
Every VPC has a main route table, and a subnet without an explicit association uses
it.

| Destination | Target | Meaning |
|---|---|---|
| `192.168.0.0/24` | `local` | Traffic within the VPC stays local. |
| `0.0.0.0/0` | Internet gateway | Illustrative route for internet-bound IPv4 traffic. |

The `local` route is created automatically. An internet gateway route must be
added deliberately and requires an attached internet gateway.

The `default_route_table_id` identifies the original route table; the
`main_route_table_id` identifies the table currently designated as main. They
normally start as the same table.

## Security Groups vs Network ACLs

| Feature | Security group | Network ACL |
|---|---|---|
| Boundary | Resource or network interface | Subnet |
| Allow rules | Supported | Supported |
| Explicit deny rules | Not supported | Supported |
| Connection tracking | Stateful | Stateless |
| Rule evaluation | Applicable rules evaluated collectively | Numbered rules evaluated in order |
| Default behaviour | Restricted inbound, allowed outbound | Default ACL allows inbound and outbound |

A **stateful** firewall tracks connections and automatically permits response
traffic. A **stateless** firewall evaluates each direction independently, so return
traffic must be explicitly allowed.

The default security group normally permits inbound traffic from resources
associated with the same group. It does not ordinarily permit arbitrary external
SSH access.

## DNS and DHCP

DNS, the Domain Name System, resolves names into IP addresses and provides other
records. A client asks a resolver for a name, receives an address and connects to
the destination. Linux hostname resolution can also use `/etc/hosts`.

DHCP, the Dynamic Host Configuration Protocol, supplies network configuration
automatically. In AWS, DHCP options can provide DNS server addresses, domain names,
NTP server information where configured and relevant NetBIOS settings. The
`dhcp_options_id` attribute identifies the options set associated with a VPC.

| VPC attribute | Purpose |
|---|---|
| `enable_dns_support` | Enables resolution through the Amazon-provided DNS resolver. |
| `enable_dns_hostnames` | Controls AWS DNS hostname behaviour for eligible resources. |

Both are required for certain private DNS capabilities. Enabling DNS support does
not by itself allocate IPv6 or create an internet gateway.

## Automatically Created VPC Components

Creating a VPC automatically creates a default network ACL, a default route table,
a main route table, a default security group and a DHCP options association.

It does not automatically create subnets, EC2 instances, an internet gateway or
the routes required for internet access.

## Network Address Usage

AWS Network Address Usage monitoring helps with network resource monitoring,
CloudWatch integration, utilisation review, capacity planning and service quota
awareness.

NAU is not simply a count of allocated IPv4 addresses. It measures relevant network
address usage for the VPC design.

## Instance Tenancy

`instance_tenancy = "default"` allows EC2 instances to use shared physical hardware
with logical isolation and is also the provider default. `dedicated` tenancy uses
hardware dedicated to the account and generally costs more.

## Related Assignments

- [Terraform Day 03 — Create an AWS VPC Using Terraform](../terraform/day-03/README.md)
- [Terraform Day 04 — Create a VPC with a Specified CIDR Block](../terraform/day-04/README.md)
- [Terraform Day 06 — Dual-Stack VPC with Amazon-Provided IPv6](../terraform/day-06/README.md)
- [AWS Day 05 — Create an EBS Volume](../aws/day-05/README.md)
- [AWS Day 06 — EC2 Instance Provisioning](../aws/day-06/README.md)
- [AWS Day 10 — Elastic IP Allocation and Association](../aws/day-10/README.md)
