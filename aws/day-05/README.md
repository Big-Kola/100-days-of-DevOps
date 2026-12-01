# Day 05 — Create an EBS Volume

- **Date:** 28 November 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** AWS
- **Day:** 05

## Business Scenario

The Nautilus DevOps team is gradually migrating infrastructure to AWS.

The team requires persistent storage that can subsequently support cloud-hosted
applications and servers. Provisioning storage independently allows infrastructure
preparation to proceed incrementally without deploying every application resource
simultaneously.

## Task Requirements

- Create an Amazon EBS volume.
- Volume name: `datacenter-volume`.
- Volume type: `gp3`.
- Volume size: 2 GiB.
- AWS region: `us-east-1`.

No EC2 instance creation, volume attachment or filesystem formatting was required.

## Implementation Configuration

| Property | Value |
|---|---|
| AWS service | Amazon Elastic Block Store |
| Implementation method | AWS Management Console |
| Region | `us-east-1` |
| Availability Zone selected | `us-east-1a` |
| Volume type | General Purpose SSD (`gp3`) |
| Capacity | 2 GiB |
| Provisioned IOPS | 3,000 |
| Provisioned throughput | 125 MiB/s |
| Snapshot source | None |
| Encryption selection | Unchecked |
| Tag key | `Name` |
| Tag value | `datacenter-volume` |

## Task Interpretation

The ticket asks for an independent block storage volume, not a running server and
not a mounted filesystem.

An EBS volume can be created before it is attached to an instance, which suits the
team's incremental migration approach. The volume is a regional service resource
that is placed in a specific Availability Zone.

The assignment specified the region, volume type, size and name. It did not specify
an Availability Zone, so one was selected during creation. It also did not request
encryption, snapshots, attachment or formatting, so those steps were left out of
the implemented scope.

Encryption is nevertheless recommended for production workloads and is documented
separately as a production consideration.

## Implementation

### Step 1 — Access the AWS Management Console

I signed in to the provided AWS lab environment and confirmed the selected region:

```text
US East (N. Virginia)
us-east-1
```

AWS usernames, passwords, account identifiers and temporary credentials are
intentionally excluded from this public documentation.

### Step 2 — Navigate to EBS Volumes

```text
AWS Management Console
→ EC2
→ Elastic Block Store
→ Volumes
→ Create volume
```

EBS is managed through the EC2 console because it provides storage for EC2
instances. The Volumes page lists existing block storage and provides the creation
workflow.

### Step 3 — Configure Storage Capacity

I selected:

```text
Volume type: General Purpose SSD (gp3)
Size: 2 GiB
```

The size satisfies the ticket exactly. Allocating additional capacity would have
increased cost without an approved requirement.

### Step 4 — Configure Storage Performance

I retained the default `gp3` performance settings:

```text
IOPS: 3000
Throughput: 125 MiB/s
```

These are the baseline values for a newly created `gp3` volume. The assignment did
not require higher performance, so the defaults were appropriate. Increasing
provisioned IOPS or throughput unnecessarily can increase cost without improving a
workload that does not need the additional capability.

### Step 5 — Select Availability Zone

I selected:

```text
us-east-1a
```

The assignment specified a region but did not specify an Availability Zone. An EBS
volume must normally reside in the same Availability Zone as the EC2 instance to
which it will be attached.

No instance attachment was performed.

### Step 6 — Configure Snapshot and Encryption Settings

The selected snapshot setting was:

```text
Don't create volume from a snapshot
```

This creates a new empty volume instead of restoring an existing backup.

Encryption was left unchecked because encryption was not specified in the
assignment. This is a lab configuration choice, not a recommendation. Encryption is
generally recommended for production workloads.

### Step 7 — Assign the Resource Name

The following tag was configured:

```text
Key: Name
Value: datacenter-volume
```

The AWS-generated volume identifier is the unique resource identity used by the
API. The `Name` tag is a human-readable label used for identification in the
console and in cost or automation reporting.

No actual volume identifier is published in this documentation.

### Step 8 — Create the Volume

I selected Create volume and AWS displayed a successful volume creation
confirmation.

The resulting Volumes page confirmed:

```text
Type: gp3
Size: 2 GiB
IOPS: 3000
Throughput: 125
```

Actual volume identifiers and AWS account identifiers are excluded from this public
documentation. An illustrative identifier would look like
`vol-0123456789abcdef0`.

The volume's `Available` state was not visible in the provided final screenshot, so
it is not claimed as independently verified. Creation itself was confirmed.

## Technical Knowledge Acquired

### 1. Amazon Elastic Block Store

Amazon EBS provides persistent block storage for Amazon EC2 instances.

An EBS volume behaves like a virtual storage disk from the operating system's
perspective. It is managed independently of the EC2 instance and can be created
before being attached to a server.

### 2. Physical Storage vs Cloud Storage

A physical computer typically requires:

- CPU.
- RAM.
- Persistent storage.
- Network interfaces.

An EC2 instance provides virtual computing resources, while EBS provides persistent
storage that can be attached independently.

| Physical comparison | Cloud comparison |
|---|---|
| A physical SSD connected to a computer | An EBS volume attached to an EC2 instance |
| The disk can outlive a particular operating-system installation | The volume can outlive a particular instance |
| The disk is physically local to the machine | The volume is attached over the AWS network fabric |

Virtualisation separates compute from storage management, which is what allows a
volume to be provisioned before a server exists.

### 3. Block, Object and File Storage

| Feature | EBS | S3 | EFS |
|---|---|---|---|
| Storage model | Block storage | Object storage | File storage |
| Typical access | Attached storage device | API-based object access | Network filesystem |
| Operating system disk | Supported | Not intended for this purpose | Not normally used as an EC2 root disk |
| Typical workload | Applications and databases | Backups, media and archives | Shared application files |
| Shared access | Normally attached to one instance for `gp3` | Multiple authorised clients | Shared filesystem access |

S3 versioning retains multiple versions of individual objects. EBS is different:
it presents a block device, and protection is normally provided through snapshots
rather than per-object versions. This distinction is relevant when comparing the
earlier object-storage work with today's block-storage task.

### 4. HDD vs SSD

- Hard disk drives use spinning magnetic disks and mechanical components.
- Solid-state drives use electronic storage without moving mechanical components.
- SSDs are typically better suited to latency-sensitive and random-access
  workloads.
- HDDs can provide cost-effective storage for large sequential workloads.

EBS offers both SSD-backed and HDD-backed volume types so that storage can be
matched to workload characteristics.

### 5. EBS Volume Types

| Volume type | Technology | Typical workload |
|---|---|---|
| `gp2` | General Purpose SSD | General applications |
| `gp3` | General Purpose SSD | General applications and operating systems |
| `io1` | Provisioned IOPS SSD | Performance-sensitive databases |
| `io2` | Provisioned IOPS SSD | Demanding critical workloads |
| `st1` | Throughput Optimised HDD | Large sequential workloads |
| `sc1` | Cold HDD | Infrequently accessed data |

### 6. General Purpose SSD gp3

`gp3` is the third-generation General Purpose SSD EBS volume type.

Its baseline performance includes:

```text
3,000 IOPS
125 MiB/s throughput
```

`gp3` permits independent performance and capacity configuration within AWS limits.
This differs from `gp2`, where baseline IOPS are more closely related to storage
capacity. A small `gp3` volume can therefore provide a useful baseline without
being forced into a large capacity just to obtain performance.

`gp3` is appropriate for general-purpose workloads such as application servers,
web servers and ordinary operating-system volumes.

### 7. Storage Capacity, IOPS, Throughput and Latency

| Metric | Meaning |
|---|---|
| Capacity | Total amount of data that can be stored |
| IOPS | Input/output operations performed per second |
| Throughput | Quantity of data transferred per second |
| Latency | Time required to complete an individual operation |

A warehouse analogy helps distinguish the metrics:

- IOPS represents the number of trucks making deliveries.
- Throughput represents the total quantity of goods delivered.
- Latency represents how long an individual delivery takes.
- Capacity represents the size of the warehouse.

IOPS is particularly important for applications performing many small storage
operations, such as transactional databases. Throughput is important for large
data transfers, such as sequential reads and writes.

### 8. Relationship Between IOPS and Throughput

The theoretical relationship is:

```text
Throughput = IOPS × I/O size
```

For the provisioned 3,000 IOPS:

| I/O size | Theoretical throughput at 3,000 IOPS | Effective limit with 125 MiB/s cap |
|---|---:|---:|
| 4 KiB | 11.72 MiB/s | 11.72 MiB/s |
| 16 KiB | 46.88 MiB/s | 46.88 MiB/s |
| 64 KiB | 187.50 MiB/s | 125 MiB/s |
| 256 KiB | 750 MiB/s | 125 MiB/s |

For example, at 4 KiB per operation:

```text
3,000 × 4,096 bytes
= 12,288,000 bytes
= 11.72 MiB/s
```

These are simplified theoretical calculations rather than benchmark results.
Actual performance depends on workload, queue depth, latency, I/O characteristics
and EC2 instance limitations. The instance's own EBS bandwidth can become the
limiting factor before the volume's provisioned performance is reached.

### 9. GB vs GiB

| Unit | Bytes |
|---|---:|
| KB | 1,000 |
| KiB | 1,024 |
| MB | 1,000,000 |
| MiB | 1,048,576 |
| GB | 1,000,000,000 |
| GiB | 1,073,741,824 |

Calculation:

```text
2 GiB = 2 × 1024³ bytes
      = 2,147,483,648 bytes
      ≈ 2.147 GB
```

Decimal units use powers of 1,000, while binary units use powers of 1,024. Cloud
providers commonly use binary units for memory and storage capacity, which is why a
2 GiB volume is larger than a strictly decimal 2 GB volume.

### 10. Root Volumes vs Additional Data Volumes

| Root volume | Additional data volume |
|---|---|
| Contains the bootable operating system | Stores additional application or business data |
| Required to boot an EBS-backed instance | Can be independently attached and managed |
| Contains operating system files | May contain logs, databases or application files |

Organisations may separate application data from operating system storage so that
data can be retained, resized, snapshotted or reattached independently of the
instance lifecycle.

### 11. EBS Volume Lifecycle

An illustrative workflow:

```text
Create volume
    ↓
Volume becomes available
    ↓
Attach to EC2
    ↓
Create filesystem if required
    ↓
Mount filesystem
    ↓
Store application data
```

Today's assignment stopped after volume creation. Attachment, filesystem creation
and mounting were not performed.

### 12. Linux Storage Administration Commands

The following commands are supplementary reference knowledge for the later stages
of the lifecycle:

| Command | Purpose |
|---|---|
| `lsblk` | Lists block storage devices |
| `df -h` | Displays mounted filesystem capacity and usage |
| `mkfs` | Creates a filesystem |
| `mount` | Mounts a filesystem |
| `umount` | Unmounts a filesystem |

Filesystem formatting can destroy existing data. A device must be identified
carefully before `mkfs` is run, especially on a server with multiple attached
volumes.

### 13. Availability Zones and EBS

An AWS region is a geographic area containing multiple isolated Availability
Zones. An Availability Zone is one or more discrete data centres within a region.

An EBS volume is a zonal resource. A volume in `us-east-1a` cannot normally be
directly attached to an EC2 instance in `us-east-1b`.

A volume can be recreated in another Availability Zone from an appropriate
snapshot. This is why the Availability Zone is an important design decision even
when the region is already known.

### 14. Persistent Storage

| Operation | EBS data behaviour |
|---|---|
| EC2 reboot | Data remains |
| EC2 stop | Data remains |
| Volume detachment | Data remains |
| EC2 termination | Depends on Delete on Termination configuration |
| Volume deletion | Data is lost unless recoverable through backups or snapshots |

Persistent storage does not eliminate the need for backups. A volume can be
deleted, corrupted or affected by an application mistake. Snapshots and a tested
restore process provide protection against those events.

### 15. Encryption Fundamentals

Encryption transforms readable data into unreadable ciphertext using cryptographic
algorithms and keys.

| Term | Meaning |
|---|---|
| Plaintext | Readable data before encryption. |
| Ciphertext | Encrypted data that is not readable without decryption. |
| Encryption key | Secret material used by the algorithm. |
| Encryption | The process of converting plaintext to ciphertext. |
| Decryption | The process of converting ciphertext back to plaintext. |

Encryption provides confidentiality if stored data is exposed without authorised
decryption access.

### 16. AWS EBS Encryption and KMS

AWS EBS encryption uses AES-256 encryption and integrates with AWS Key Management
Service.

Encryption and decryption are normally handled transparently for an appropriately
authorised EC2 instance. Applications can continue using ordinary filesystem
operations.

EBS encryption protects:

- Data stored on encrypted volumes.
- Data transferred between supported EC2 instances and encrypted volumes.
- Snapshots created from encrypted volumes.
- Volumes restored from encrypted snapshots.

EBS encryption does not prevent every form of unauthorised access. A compromised
application with legitimate access to mounted data may still read the information.
Encryption protects data at rest and in transit on supported paths; it does not
replace application authorisation.

### 17. Encryption vs Access Control

| Security mechanism | Purpose |
|---|---|
| Security group | Controls network traffic |
| SSH security | Controls remote access |
| Linux file permissions | Controls file access |
| SELinux | Restricts process behaviour through security policies |
| Encryption | Protects data confidentiality |

These controls complement each other as part of defence in depth.

Today's SELinux assignment is a useful comparison. SELinux restricts what a process
may access even when ordinary file permissions would allow it. Encryption protects
the underlying data if storage is exposed. Neither control is sufficient on its
own.

### 18. Encrypting an Existing Volume

An existing unencrypted EBS volume cannot simply have its encryption setting
changed in place.

An illustrative migration workflow is:

1. Create a snapshot of the existing volume.
2. Create an encrypted replacement volume from the snapshot.
3. Attach the replacement volume.
4. Verify data integrity and application functionality.
5. Safely retire the original volume when appropriate.

This process was not executed during today's assignment. It is included as
production guidance for teams that need to correct an unencrypted volume.

### 19. Storage Cost Optimisation

- EBS volumes can incur charges even when unattached.
- Additional provisioned IOPS and throughput can increase costs.
- Storage type and capacity should reflect actual workload requirements.
- Unnecessary storage resources should be removed through approved procedures.
- Encryption itself does not add an EBS encryption surcharge, but certain KMS
  configurations and operations can incur costs.

Selecting `gp3` at 2 GiB with baseline performance was cost-appropriate for the
assignment. Production decisions should be reviewed against measured workload
requirements rather than assumptions.

## Verification Summary

| Requirement | Result |
|---|---|
| Name tag | `datacenter-volume` |
| Volume type | `gp3` |
| Capacity | 2 GiB |
| Region | `us-east-1` |
| Selected Availability Zone | `us-east-1a` |
| IOPS | 3000 |
| Throughput | 125 MiB/s |
| Creation confirmation | Successful |
| Available status | Not independently visible in final screenshot |
| Instance attachment | Not required |
| Official KodeKloud assessment | Not independently confirmed |

## Key Takeaways

- EBS provides persistent block storage that can be created independently of an
  EC2 instance.
- EBS volumes are zonal resources and must normally match the instance's
  Availability Zone for attachment.
- `gp3` provides a 3,000 IOPS and 125 MiB/s baseline and allows performance to be
  configured separately from capacity.
- IOPS, throughput, latency and capacity describe different aspects of storage
  performance.
- `GiB` uses powers of 1,024 and is not identical to decimal `GB`.
- The `Name` tag is a label, not the unique AWS volume identifier.
- Creation confirmation does not by itself prove that a volume has reached the
  available state.
- Encryption is recommended for production even though the lab left it unchecked.
- EBS encryption complements, rather than replaces, network, identity and
  application access controls.

## Skills Acquired

- AWS storage provisioning.
- Amazon EBS administration.
- Block storage fundamentals.
- Storage performance configuration.
- IOPS and throughput analysis.
- Storage capacity planning.
- AWS resource tagging.
- Availability Zone awareness.
- Cloud storage encryption fundamentals.
- AWS KMS fundamentals.
- Storage cost optimisation.

## Potential CV Achievement

Provisioned Amazon EBS `gp3` storage using the AWS Management Console, applying
storage capacity configuration, performance considerations, resource tagging and
Availability Zone planning.

## Related References

- [AWS Fundamentals](../../resources/aws-fundamentals.md)
- [Networking Fundamentals](../../resources/networking-fundamentals.md)
- [AWS Learning Track](../README.md)
- [Main Portfolio README](../../README.md)
