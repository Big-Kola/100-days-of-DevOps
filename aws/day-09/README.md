# Day 09 — Enable EC2 Termination Protection

- **Date:** 3 December 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** AWS
- **Day:** 09
- **Status:** Verified by console confirmation; protection not tested through an actual termination request.

## Business Scenario

During an AWS infrastructure migration, the Nautilus DevOps team identified an
EC2 instance that had been provisioned without termination protection.

The objective was to enable protection against accidental administrative deletion
of the existing instance. The change had to preserve the running workload and
avoid replacing, stopping or rebuilding the instance.

## Task Requirements

| Requirement | Value |
|---|---|
| AWS service | Amazon EC2 |
| Instance name | `devops-ec2` |
| Region | `us-east-1` |
| Required configuration | Termination protection enabled |

No new instance, storage change or application change was required.

## Implementation Environment

| Property | Observed value |
|---|---|
| Implementation method | AWS Management Console |
| Instance type | `t2.micro` |
| Availability Zone | `us-east-1a` |
| Instance state before change | Running |
| Status checks before change | 2/2 passed |

## Task Interpretation

Termination protection is a resource-level EC2 attribute that rejects supported
termination requests while it is enabled. The task was therefore a lifecycle
configuration change to an existing instance, not a provisioning task.

The appropriate implementation was to locate the existing instance, enable the
protection through the console and confirm the successful notification. No
termination test was required, and deliberately attempting one would have added
risk without being part of the assignment.

## Successful Implementation

### Step 1 — Access the AWS Management Console

I signed in using the supplied lab credentials and confirmed that the selected
region was `us-east-1`.

Credentials, account identifiers and login URLs are deliberately excluded from
this repository.

### Step 2 — Locate the Existing EC2 Instance

The existing instance was located through the console:

```text
AWS Management Console
→ EC2
→ Instances
→ devops-ec2
```

The existing instance was selected. No new EC2 instance was required.

The instance ID and public address are not reproduced. The console view confirmed
that the instance was running and that its status checks had passed before the
change.

### Step 3 — Configure Termination Protection

The configuration workflow was:

```text
Actions
→ Instance settings
→ Change termination protection
```

The **Enable** option was selected and the configuration was saved.

This modified the instance's termination protection attribute. It did not require
a stop, start, reboot or replacement.

### Step 4 — Verify Successful Modification

The AWS console displayed a successful notification confirming that termination
protection had been enabled.

The meaningful evidence is the successful confirmation and the fact that the
instance remained in its existing running state. The actual instance identifier is
not preserved in this documentation.

No instance stop, restart or termination operation was required.

## Technical Knowledge Acquired

### 1. EC2 Termination Protection

Termination protection prevents accidental termination of an EC2 instance through
supported AWS management interfaces.

The underlying EC2 attribute is:

```text
DisableApiTermination
```

When enabled, an API-based termination request is normally rejected until the
protection is disabled by an appropriately authorised identity. The console
setting is a presentation of that underlying resource attribute.

Termination protection is an operational safeguard. It reduces the chance that a
momentary administrative mistake destroys a running instance, but it is not a
substitute for backups, change management or high availability.

### 2. Stop vs Reboot vs Terminate

| Operation | Meaning |
|---|---|
| Stop | Temporarily shuts down an instance. |
| Start | Boots a stopped instance. |
| Reboot | Restarts the operating system. |
| Terminate | Permanently removes the EC2 instance. |

Stopping an EBS-backed instance normally preserves its root volume and data while
ending the running processes and clearing memory. Starting it again boots the
operating system from the preserved storage. A reboot restarts the operating
system without the longer stop/start lifecycle, although application availability
is still interrupted.

Termination is different in kind: the instance is permanently removed. Associated
EBS volumes may or may not be deleted depending on their `DeleteOnTermination`
settings. Termination protection addresses that permanent lifecycle operation.

### 3. Stop Protection vs Termination Protection

| Operation through supported AWS interfaces | Stop protection | Termination protection |
|---|---|---|
| Stop | Blocked | Allowed |
| Start | Allowed | Allowed |
| Reboot | Allowed | Allowed |
| Terminate | Blocked | Blocked |

| AWS attribute | Purpose |
|---|---|
| `DisableApiStop` | Controls stop protection. |
| `DisableApiTermination` | Controls termination protection. |

These are separate configuration settings. Enabling termination protection does
not automatically enable stop protection, and enabling stop protection does not
automatically enable termination protection.

This relates to the previous stop protection assignment involving
`nautilus-ec2`. In that assignment, stop protection was enabled to prevent
accidental shutdown. Today's assignment protects against accidental deletion.
Both are resource-level lifecycle guardrails, but they cover different operations.

The precise behaviour and any service-specific exceptions should be verified
against current official AWS documentation, because interface behaviour and
service integrations can change.

### 4. Non-Disruptive Infrastructure Configuration Changes

An important technical lesson was that both stop protection and termination
protection can be modified while an eligible EC2 instance is running.

| Configuration change | Normally requires instance stop? |
|---|---|
| Enable termination protection | No |
| Enable stop protection | No |
| Modify `Name` tag | No |
| Modify security group rules | No |
| Associate Elastic IP | No |
| Enable detailed monitoring | No |
| Change instance type using standard resize workflow | Yes |

The distinction is between management configuration and virtual hardware
configuration. Management attributes describe how AWS manages the resource.
Virtual hardware attributes describe the compute resources allocated to the
running instance.

### 5. EC2 Management Configuration vs Virtual Hardware

| Layer | Examples |
|---|---|
| Management configuration | Tags, termination protection, stop protection. |
| Virtual hardware | Instance type, CPU capacity, RAM. |
| Operating system | Linux or Windows. |
| Application | Web server, database or business software. |

Management attributes can often be modified without stopping the operating
system because they do not change the virtual machine's allocated hardware or its
running kernel. Changing the instance type does affect virtual hardware, so the
standard workflow requires the instance to be stopped.

This relates to the previous `t2.micro` to `t2.nano` right-sizing assignment, where
the instance had to be stopped before the instance type could be changed.

### 6. Instance Resizing with Termination Protection Enabled

Termination protection does not prevent normal instance stopping. Therefore, an
appropriately authorised administrator can resize a compatible EBS-backed
instance while termination protection remains enabled, provided no stop
protection or other restriction prevents the operation.

The resizing workflow would still require stopping and starting the instance.
Termination protection only rejects the termination operation; it does not make
the instance permanently immutable.

### 7. Intentionally Terminating a Protected Instance

Illustrative workflow:

```text
Approved termination request
          ↓
Review associated infrastructure
          ↓
Confirm backups and retention requirements
          ↓
Disable applicable protection settings
          ↓
Terminate instance
          ↓
Verify associated resource behaviour
```

This is a conceptual workflow only. No termination attempt was performed.

A deliberate termination should be treated as a change-managed operation with an
explicit decision about EBS volumes, snapshots, DNS records, load balancer
targets, monitoring and dependent resources.

### 8. Termination Protection Limitations

Termination protection does not cover every possible termination mechanism.
Relevant exceptions can include:

- Auto Scaling termination.
- Operating system initiated shutdown where shutdown behaviour is configured to
  terminate.
- Other service-managed lifecycle operations where applicable.

The exact behaviour depends on the service and configuration, so it should be
checked against official AWS documentation for the relevant interface and
workflow.

Termination protection should not be described as an absolute guarantee that an
instance can never be deleted. It is one control among several.

### 9. EBS Storage and DeleteOnTermination

EC2 termination protection and EBS volume lifecycle settings are different
controls.

```text
DeleteOnTermination
```

This setting controls whether an associated EBS volume is automatically deleted
when its EC2 instance terminates.

- A root EBS volume contains the operating system and is created during launch.
- Additional data volumes can be attached independently.
- Volumes can be detached and attached to compatible instances in the same
  Availability Zone, subject to the relevant lifecycle rules.
- EBS volumes can be deleted independently of an instance.
- Persistent storage should be protected according to its value and retention
  requirements.
- Snapshots can support recovery, but a snapshot is not a live volume.

Termination protection does not independently protect every EBS volume against
deletion. An administrator must review `DeleteOnTermination` and snapshot
practices separately.

### 10. Termination Protection vs Backups

| Termination protection | Backups |
|---|---|
| Prevents certain accidental administrative operations. | Enable recovery from data loss. |
| Does not create recoverable copies. | Creates recoverable copies. |
| Does not prevent application data corruption. | May support recovery from corruption. |
| Operational safeguard. | Disaster recovery mechanism. |

Protection reduces the chance of a particular class of mistake. Backups address
recovery when data is lost or corrupted regardless of the cause.

This relates to today's Terraform AMI creation assignment. An AMI can provide a
reusable machine image for recreating an instance, while EBS snapshots support
volume recovery. Neither replaces a complete application-aware backup strategy.

### 11. Infrastructure Guardrails

Guardrails are technical or procedural controls that prevent or limit undesirable
infrastructure operations.

- Resource lifecycle safeguards.
- Human error prevention.
- IAM access controls.
- Least privilege.
- Change management.
- Operational reliability.
- Defence in depth.

Defence in depth means layering independent controls. IAM can restrict who may
call a termination API, while termination protection can reject a termination even
when the caller is authorised. Together they reduce the chance that a single
mistake or a single compromised credential causes irreversible damage.

### 12. High Availability and Disaster Recovery

| Concept | Purpose |
|---|---|
| Stop protection | Prevents certain accidental shutdown and termination operations. |
| Termination protection | Prevents certain accidental deletion operations. |
| AMI | Supports recreation of a captured machine environment. |
| EBS snapshot | Supports point-in-time volume recovery. |
| High availability | Minimises service disruption. |
| Disaster recovery | Restores systems following disruptive events. |

Memory aid: protection prevents certain mistakes, backups enable recovery, and
high availability minimises disruption.

A protected instance can still become unavailable because of an operating system
fault, a failed application deployment, a network problem, an Availability Zone
event or an underlying infrastructure failure. Protection is therefore not a
high-availability design.

## Verification Summary

| Requirement | Result |
|---|---|
| Correct instance identified | Confirmed |
| Correct region | `us-east-1` |
| Termination protection enabled | Confirmed by console notification |
| Instance shutdown required | No |
| Actual termination test | Not performed |
| Official KodeKloud assessment | Not independently captured |

## Key Takeaways

- Termination protection is a resource-level EC2 safeguard against accidental
  deletion through supported AWS interfaces.
- It maps to the `DisableApiTermination` attribute.
- Stop protection and termination protection are separate settings.
- Both can normally be changed while an eligible instance is running.
- Termination protection does not prevent normal stop or resize operations.
- Auto Scaling and operating-system shutdown behaviour can require separate
  consideration.
- EBS volume deletion and snapshot retention are separate lifecycle concerns.
- Protection prevents some mistakes; backups and high availability address other
  failure modes.

## Skills Acquired

- EC2 administration.
- Termination protection.
- Infrastructure lifecycle management.
- Non-disruptive configuration management.
- Operational safety.
- Infrastructure guardrails.
- EBS lifecycle awareness.
- Disaster recovery fundamentals.

## Potential CV Achievement

Implemented Amazon EC2 termination protection to mitigate accidental resource
deletion and strengthen infrastructure lifecycle safeguards without requiring
instance downtime.

## Related References

- [AWS Fundamentals](../../resources/aws-fundamentals.md)
- [AWS Day 05 — Create an EBS Volume](../day-05/README.md)
- [AWS Day 06 — EC2 Instance Provisioning](../day-06/README.md)
- [AWS Day 07 — EC2 Instance Right-Sizing](../day-07/README.md)
- [AWS Day 08 — Enable EC2 Stop Protection](../day-08/README.md)
- [Terraform Day 08 — Create an AMI from an Existing EC2 Instance](../../terraform/day-08/README.md)
- [AWS Learning Track](../README.md)
- [Main Portfolio README](../../README.md)
- [Change termination protection for an instance](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/Using_ChangingDisableAPITermination.html)
- [EC2 stop protection](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-stop-protection.html)
- [Amazon Machine Images](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/AMIs.html)
