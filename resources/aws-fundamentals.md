# AWS Fundamentals

A cumulative reference of AWS services and concepts used across assignments.

## Identity and Access Management

_To be populated as assignments are completed._

## EC2 and Key Pairs

Amazon Elastic Compute Cloud provides resizable virtual servers. An EC2 instance
combines an AMI, an instance type, network placement, security groups, storage and
optional authentication material.

- An **AMI** defines the initial operating system and software environment.
- An **instance type** defines the allocated compute, memory and network
  resources. `t2.micro` is a burstable type with 1 vCPU and 1 GiB of RAM.
- A **key pair** provides SSH public key authentication. The public key is
  associated with the instance and the private key is retained by the user. RSA is
  one supported key type.
- The EC2 **Name** field creates a `Name` tag; it is not the unique instance ID.
- A **root volume** is created during launch and contains the operating system.
  It is distinct from an independently provisioned EBS volume.
- Common lifecycle states are pending, running, stopping, stopped, shutting down
  and terminated.
- **System status checks** monitor AWS infrastructure; **instance status checks**
  monitor the operating system and instance configuration. A running instance is
  not necessarily a fully healthy instance.
- Automatically assigned public IPv4 addresses are not the same as Elastic IPs.
  Public IPs can change after stop and start, while a retained Elastic IP can
  provide a stable endpoint.
- Detailed CloudWatch monitoring changes metric granularity; disabling it does not
  necessarily remove all basic EC2 metrics.

Related assignment: [AWS Day 06 — EC2 Instance Provisioning](../aws/day-06/README.md).

## Elastic IP Addresses and Public Addressing

An Elastic IP address is a static public IPv4 address allocated to an AWS account
for use with resources in a region. It can be associated with an EC2 instance or a
network interface and reassociated when required.

| Operation | Meaning |
|---|---|
| Allocate | Reserve an Elastic IP for the account. |
| Associate | Map the address to an instance or network interface. |
| Disassociate | Remove the mapping while retaining the allocation. |
| Reassociate | Move the mapping to another resource. |
| Release | Return the allocation to AWS. |

An **allocation ID** identifies the address allocation. An **association ID**
identifies a particular mapping between the address and a resource. Confusing the
two can produce errors such as `InvalidAllocationID.NotFound`, which means the
referenced allocation is not available.

An automatically assigned public IPv4 address is not an Elastic IP. The automatic
address is normally released on stop and may change on the next start. A reboot
does not normally change it. An associated Elastic IP remains stable across stop
and start and can be moved between resources.

An Elastic IP is associated at the network-interface layer. The instance keeps its
private IPv4 address, and AWS translates between the public and private addresses
for internet traffic.

An Elastic IP provides addressing, not connectivity. Reachability also requires an
attached internet gateway, a route to that gateway, security group and network ACL
rules, an operating system firewall that permits the traffic and an application
listening on the expected port.

A fixed public address is not a high-availability design. Resilient workloads use
multiple instances, health checks, load balancing and data replication. An Elastic
IP can support a stable endpoint or a failover pattern, but it does not remove a
single point of failure by itself.

Public IPv4 addresses can incur charges, including in some cases when an Elastic
IP is allocated but not associated with a running resource. Unused allocations
should be reviewed, tagged and released. Current pricing and rules should be
checked against official AWS documentation.

Related assignment: [AWS Day 10 — Elastic IP Allocation and Association](../aws/day-10/README.md).

## EC2 Right-Sizing and Lifecycle

Right-sizing matches provisioned capacity to actual workload requirements. It can
scale up or down, and it is an ongoing activity driven by monitoring rather than a
single measurement.

| Concept | Meaning |
|---|---|
| Vertical scaling | Change the capacity of an existing instance. |
| Horizontal scaling | Change the number of instances. |
| Scale up / down | Increase or reduce existing instance capacity. |
| Scale out / in | Increase or reduce the instance count. |

Changing an instance type requires the instance to be stopped in the standard
console workflow. For an EBS-backed instance, a stop preserves the root volume,
operating system, installed software and EBS data, while running processes and RAM
contents are lost. The instance ID and primary private IPv4 address are retained.
An automatically assigned public IPv4 address is normally released and reassigned
on the next start; a retained Elastic IP can provide a stable address. A reboot
does not ordinarily change the automatically assigned public address.

T2 instances are burstable. They earn CPU credits while below their baseline and
consume them when bursting above it. One credit represents one vCPU at 100%
utilisation for one minute. Two types with the same vCPU count can therefore have
different sustained performance because memory, baseline percentage and credit
earning rates differ. `t2.micro` has 1 vCPU and 1 GiB RAM; `t2.nano` has 1 vCPU and
0.5 GiB RAM with a lower CPU baseline.

Right-sizing decisions should consider CPU, memory, CPU credit balance, disk
utilisation, IOPS, throughput, network traffic, application latency, error rate
and peak workload over time. EC2 basic metrics do not expose memory or filesystem
utilisation directly; the CloudWatch Agent or another monitoring tool is generally
required for those.

Related assignment: [AWS Day 07 — EC2 Instance Right-Sizing](../aws/day-07/README.md).

## EBS and Block Storage

Amazon Elastic Block Store provides persistent block storage for EC2 instances. An
EBS volume behaves like a virtual disk and can be created before an instance
exists.

| Storage model | Service | Typical use |
|---|---|---|
| Block | Amazon EBS | Operating systems, applications and databases |
| Object | Amazon S3 | Backups, media, archives and object versioning |
| File | Amazon EFS | Shared filesystem access across instances |

EBS is zonal. A volume in one Availability Zone cannot normally be attached to an
instance in a different Availability Zone. It can be recreated elsewhere from a
snapshot.

| Volume type | Technology | Typical workload |
|---|---|---|
| `gp2` | General Purpose SSD | General applications |
| `gp3` | General Purpose SSD | General applications and operating systems |
| `io1` | Provisioned IOPS SSD | Performance-sensitive databases |
| `io2` | Provisioned IOPS SSD | Demanding critical workloads |
| `st1` | Throughput Optimised HDD | Large sequential workloads |
| `sc1` | Cold HDD | Infrequently accessed data |

`gp3` provides a baseline of 3,000 IOPS and 125 MiB/s and allows performance to be
configured independently of capacity. `gp2` baseline performance is more closely
tied to capacity.

| Metric | Meaning |
|---|---|
| Capacity | Total data that can be stored |
| IOPS | Input/output operations per second |
| Throughput | Data transferred per second |
| Latency | Time to complete an individual operation |

The theoretical relationship is:

```text
Throughput = IOPS × I/O size
```

It is a simplification. Actual performance depends on workload, queue depth,
latency, I/O characteristics and instance limits.

Binary and decimal units differ: 2 GiB is `2 × 1024³` bytes, or 2,147,483,648
bytes, which is approximately 2.147 GB.

An EBS volume is persistent across instance reboots, stops and detachment. It can
be lost on volume deletion unless protected by snapshots. The EC2 termination
behaviour depends on the Delete on Termination setting.

EBS encryption uses AES-256 and integrates with AWS KMS. It protects data at rest,
data in transit on supported paths, snapshots and volumes restored from encrypted
snapshots. An existing unencrypted volume cannot simply be switched in place; an
illustrative migration is to snapshot the volume, create an encrypted replacement
from the snapshot, verify it and retire the original.

Related assignment: [AWS Day 05 — Create an EBS Volume](../aws/day-05/README.md).

## VPCs and Subnets

A VPC is a logically isolated virtual network. A subnet is a smaller network
within a VPC and resides in a single Availability Zone. A VPC can contain IPv4
and IPv6 address space.

AWS IPv4 VPC CIDR blocks generally support prefixes between `/16` and `/28`. AWS
reserves five IPv4 addresses within each standard subnet.

A dual-stack VPC supports IPv4 and IPv6. `assign_generated_ipv6_cidr_block = true`
requests an Amazon-provided IPv6 CIDR, which uses a `/56` prefix. Supporting IPv6
on the VPC does not automatically configure instances, routes or security rules
for IPv6.

Related assignments: [Terraform Day 03](../terraform/day-03/README.md),
[Terraform Day 04](../terraform/day-04/README.md),
[Terraform Day 06](../terraform/day-06/README.md).

## Security Groups and Network ACLs

Security groups are stateful virtual firewalls associated with resources such as
EC2 network interfaces. They evaluate rules to allow traffic and normally permit
return traffic for allowed connections.

The **default security group** normally permits inbound traffic from resources
associated with the same security group and allows outbound traffic. It does not
ordinarily permit arbitrary external SSH connections.

A valid key pair, network connectivity, security group rules and operating system
permissions are independent requirements. A key pair alone does not guarantee SSH
connectivity.

Network ACLs operate at the subnet level and are stateless, so return traffic must
be explicitly allowed by the applicable rules.

## S3 and Versioning

_To be populated as assignments are completed._

## EC2 Stop and Termination Protection

EC2 provides resource-level safeguards against accidental lifecycle operations.
They are attributes of the instance rather than separate infrastructure.

| Attribute | Purpose |
|---|---|
| `DisableApiStop` | Controls API stop protection. |
| `DisableApiTermination` | Controls API termination protection. |

| Operation through supported EC2 management interfaces | Stop protection | Termination protection |
|---|---|---|
| Stop | Blocked | Allowed |
| Start | Allowed | Allowed |
| Reboot | Allowed | Allowed |
| Terminate | Blocked | Blocked |

Stop protection can block API-based termination without automatically enabling the
separate termination protection attribute. Console settings modify underlying EC2
resource attributes.

Stop protection does not prevent operating system initiated shutdowns, AWS
scheduled stop events, underlying infrastructure failures or every Auto Scaling
termination scenario. It is an operational safeguard, not a high-availability
mechanism, and it does not reduce compute cost while the instance runs.

Termination protection controls accidental deletion through supported AWS
management interfaces. It is separate from stop protection. Auto Scaling
termination, operating-system shutdown behaviour configured to terminate, and
other service-managed lifecycle operations can require separate consideration.
Termination protection is not an absolute guarantee that an instance can never be
deleted.

Both protection attributes can normally be changed while an eligible instance is
running. They are management configuration rather than virtual hardware, so they
do not require the stop/start workflow used for an instance type change. Stop
protection does not prevent a normal stop, and termination protection does not
prevent the stop required for resizing.

Terraform exposes related arguments such as `disable_api_stop` and
`disable_api_termination`. These are supplementary references and should be
verified against the official provider documentation.

### Operational safety

Guardrails reduce the chance that a momentary administrative mistake causes an
outage. They work best when layered with other controls:

- Approved maintenance windows.
- Least-privilege IAM permissions.
- Resource-level protections.
- Auditability and change records.
- Monitoring and automated recovery.
- Backups and tested restore procedures.

Defence in depth means no single control is relied upon exclusively.

### Lifecycle protection and EBS

Termination protection is distinct from the EBS `DeleteOnTermination` setting.
The former rejects certain instance termination requests; the latter controls
whether an associated EBS volume is deleted when termination does occur. Root and
data volumes can have different lifecycle requirements.

Protection prevents certain mistakes. Backups and snapshots enable recovery. High
availability reduces disruption. These mechanisms are complementary rather than
interchangeable.

### AMIs and EBS snapshots

An Amazon Machine Image is a reusable machine image from which EC2 instances can
be launched. An EBS-backed AMI generally references one or more EBS snapshots that
capture volume data, together with launch metadata such as architecture and root
device mapping.

| AMI | EBS snapshot |
|---|---|
| Used to launch instances. | Point-in-time representation of volume data. |
| Contains launch-related metadata. | Represents volume contents. |
| Can reference one or more snapshots. | Can support creation of volumes. |
| Supports machine recreation. | Supports storage recovery. |

Creating an AMI from an existing instance consumes an instance identifier; the
reverse operation, launching an instance, consumes an AMI identifier. AMI IDs are
region-specific. An AMI does not preserve live RAM contents or running process
state as an ordinary machine image.

Snapshot retention and AMI deregistration are separate lifecycle concerns. A
complete recovery strategy may combine termination protection, AMIs, EBS
snapshots and application-aware backups.

Related assignments: [AWS Day 08 — Enable EC2 Stop Protection](../aws/day-08/README.md),
[AWS Day 09 — Enable EC2 Termination Protection](../aws/day-09/README.md),
[AWS Day 07 — EC2 Instance Right-Sizing](../aws/day-07/README.md),
[Terraform Day 08 — Create an AMI from an Existing EC2 Instance](../terraform/day-08/README.md).

## Load Balancing and Auto Scaling

_To be populated as assignments are completed._

## CloudWatch Monitoring

Amazon CloudWatch provides monitoring for AWS resources and applications. EC2
publishes basic metrics, and detailed monitoring can provide more frequent metric
delivery. Monitoring should be combined with status checks and application-level
health verification.

## FinOps and Cost Optimisation

FinOps is a collaborative discipline for maximising the business value of
technology expenditure. It combines cost visibility, resource utilisation,
cost-aware engineering and a balance between expenditure, performance and
reliability.

- Right-sizing is a practical optimisation technique, supported by historical
  utilisation data and an agreed performance margin.
- Illustrative compute savings can be estimated from hourly prices, but actual
  savings depend on operating hours, billing arrangements and separate charges for
  storage, public IPv4 and networking.
- Cost calculations should not be presented as realised business savings unless
  they have actually been measured.

## Cloud Security and Cost Awareness

- Apply least-privilege security groups and avoid unnecessary public exposure.
- Encrypt EBS storage where appropriate.
- Handle private keys securely and never publish them.
- Select instance types and storage according to workload requirements.
- Monitor instance health and review resource utilisation.
- Running instances, allocated storage and public addresses can incur charges.
- Remove unused resources and understand the billing implications of each service.

These are production recommendations. Lab assignments may intentionally use
simpler settings to satisfy the task requirements.

Related assignment: [AWS Day 06 — EC2 Instance Provisioning](../aws/day-06/README.md).
