# Day 07 — EC2 Instance Right-Sizing

- **Date:** 1 December 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** AWS
- **Day:** 07

## Business Scenario

During an incremental AWS infrastructure migration, the Nautilus DevOps team
identified an underutilised EC2 instance.

The team decided to reduce its computing capacity to improve resource utilisation
and minimise unnecessary infrastructure expenditure.

## Task Requirements

- Locate the existing EC2 instance named `devops-ec2`.
- Confirm initial status checks have completed before making changes.
- Change the instance type from `t2.micro` to `t2.nano`.
- Ensure the instance is running after the change.

The assignment does not require creating a new instance, changing the operating
system, altering storage, changing the security group or measuring actual
business savings.

## Implementation Environment

| Property | Value |
|---|---|
| AWS service | Amazon EC2 |
| Implementation method | AWS Management Console |
| Region | `us-east-1` |
| Instance name | `devops-ec2` |
| Original instance type | `t2.micro` |
| New instance type | `t2.nano` |
| Final instance state | Running |
| Final status checks | 2/2 checks passed |

## Task Interpretation

Right-sizing an existing instance means changing its allocated computing
capacity rather than replacing it. The assignment therefore required an in-place
resize of the existing instance, preserving its identity, storage and
configuration.

The change was a scale-down operation: both instance types have one vCPU, but
`t2.nano` provides less memory and a lower CPU baseline than `t2.micro`.

Because the instance type is virtual hardware, the instance had to be stopped
before the type could be changed through the console workflow. It was then
started again and verified.

## Implementation

### Step 1 — Access the AWS Management Console

I signed in to the provided AWS environment and confirmed the selected region.

```text
US East (N. Virginia)
us-east-1
```

Temporary credentials, account identifiers and login URLs are not published in
this repository.

### Step 2 — Locate the Existing EC2 Instance

```text
AWS Management Console
→ EC2
→ Instances
→ devops-ec2
```

The existing instance was identified rather than launching a replacement. Working
with the existing resource preserves its instance identity, EBS volumes and
network configuration.

### Step 3 — Stop the Instance

The instance was selected and the following workflow was used:

```text
Instance state
→ Stop instance
```

The instance must be stopped before changing its instance type through the
implemented workflow.

Stopping an EBS-backed instance preserves its EBS storage. The operating system,
installed software and persistent application data remain on the attached
volumes; running processes and RAM contents do not survive the stop.

The engineering ticket required checking the initial instance health before making
changes. However, independent evidence of that initial check was not captured.
The requirement is recorded here for completeness, but the initial health state is
not claimed as independently verified.

### Step 4 — Change the Instance Type

```text
Actions
→ Instance settings
→ Change instance type
```

The new type was selected:

```text
t2.nano
```

The modification was applied. Changing the instance type changes the virtual
hardware presented to the operating system; it does not rebuild the instance or
replace its volumes.

### Step 5 — Restart the Instance

```text
Instance state
→ Start instance
```

The existing instance started with its updated virtual hardware configuration.

### Step 6 — Verify the Final Configuration

The screenshots confirmed:

```text
Instance name: devops-ec2
Instance type: t2.nano
Instance state: Running
Status checks: 2/2 checks passed
```

The instance ID remained unchanged. This confirms that the existing instance was
resized rather than replaced with a newly created instance.

Actual instance identifiers and public IP addresses are intentionally excluded
from this documentation.

## Technical Knowledge Acquired

### 1. Resource Right-Sizing

Right-sizing is the process of matching infrastructure capacity to actual workload
requirements.

Its objective is to balance:

- Performance.
- Resource utilisation.
- Infrastructure cost.
- Reliability.
- Future workload requirements.

Right-sizing can involve either increasing or decreasing capacity. It is an
ongoing engineering activity rather than a one-off action, because workloads
change over time.

### 2. Underutilisation vs Overutilisation

| Underutilisation | Overutilisation |
|---|---|
| Provisioned resources exceed workload requirements | Workload demand places excessive pressure on available resources |
| Can result in unnecessary expenditure | Can result in degraded application performance |
| May justify downsizing | May justify upsizing or scaling out |

Appropriate utilisation thresholds depend on workload requirements, service
objectives and acceptable safety margins. A single CPU utilisation percentage is
not universally appropriate: a latency-sensitive service may need significant
headroom, while a batch worker may safely run closer to capacity.

### 3. Instance Type Comparison

| Specification | t2.micro | t2.nano |
|---|---:|---:|
| vCPU | 1 | 1 |
| Memory | 1 GiB | 0.5 GiB |
| Memory in MiB | 1024 | 512 |
| Baseline CPU utilisation | 10% | 5% |
| CPU credits earned per hour | 6 | 3 |
| Hourly Linux compute price displayed in the lab | $0.0116 | $0.0058 |

The displayed prices were specific to the lab context and must not be presented
as guaranteed current AWS prices. Actual pricing varies by region, operating
system, billing arrangement and the date of purchase.

### 4. Illustrative Compute Cost Reduction

Using the hourly prices displayed in the assignment:

```text
Cost reduction = Original hourly cost - New hourly cost
               = $0.0116 - $0.0058
               = $0.0058 per hour
```

Percentage reduction:

```text
Percentage reduction = (0.0058 / 0.0116) × 100
                     = 50%
```

Illustrative monthly comparison assuming 730 running hours:

| Instance type | Monthly compute cost |
|---|---:|
| t2.micro | $8.468 |
| t2.nano | $4.234 |
| Potential monthly compute saving | $4.234 |

These are illustrative compute-only calculations. Actual expenditure depends on
operating hours, billing arrangements and applicable prices. EBS storage, public
IPv4, networking and other AWS charges are separate.

Actual realised business savings were not measured. The calculation demonstrates
the potential effect of the resize under the lab's displayed prices.

### 5. Burstable CPU Performance

T2 instances are burstable general-purpose instances. They have a baseline CPU
performance allowance and use CPU credits to support higher temporary
utilisation.

One CPU credit represents one vCPU operating at 100% utilisation for one minute.

| Concept | Meaning |
|---|---|
| CPU baseline | The sustained CPU performance the instance is designed to provide. |
| CPU credit accumulation | Credits accrue while the instance runs below its baseline. |
| CPU credit consumption | Credits are consumed while the instance runs above its baseline. |
| Bursting above baseline | Temporary higher performance funded by accumulated credits. |
| Sustained CPU performance | Long-term performance is limited by credit earning and spending. |

Identical vCPU counts do not guarantee identical sustained performance. A
`t2.micro` and a `t2.nano` both have one vCPU, but they differ in memory, baseline
percentage and credit earning rate. A workload near the baseline of the smaller
type can exhaust its credits and be throttled.

### 6. Vertical vs Horizontal Scaling

| Scaling operation | Meaning |
|---|---|
| Scale up | Increase the computing capacity of an existing instance. |
| Scale down | Reduce the computing capacity of an existing instance. |
| Scale out | Increase the number of instances. |
| Scale in | Reduce the number of instances. |

Today's assignment involved vertical scaling, specifically scaling down.

```text
Vertical scaling:
Small server → Larger server

Horizontal scaling:
One server → Multiple servers
```

Right-sizing concerns matching capacity to requirements, while scaling describes
how capacity is adjusted. A resize is therefore a vertical scaling action
performed for right-sizing reasons.

### 7. Why Stop the Instance Before Resizing?

Changing the instance type modifies the virtual hardware available to the
operating system.

```text
Running — t2.micro
        ↓
Stopped
        ↓
Instance type changed
        ↓
Running — t2.nano
        ↓
Health checks verified
```

This operation introduces downtime for a standalone instance. Production
environments may require an approved maintenance window or a more resilient
deployment architecture, such as placing the instance behind a load balancer and
draining it before the change.

### 8. Stop vs Start vs Reboot vs Terminate

| Operation | Meaning |
|---|---|
| Stop | Shut down the instance while retaining its EBS-backed storage. |
| Start | Boot a stopped instance. |
| Reboot | Restart the operating system. |
| Terminate | Permanently remove the instance, with storage behaviour depending on configuration. |

Stopping an EBS-backed instance does not normally delete its operating system or
persistent application data. Termination is a destructive lifecycle action and
must be treated differently from a stop.

### 9. Infrastructure Behaviour During Stop-Start

| Component | Expected behaviour |
|---|---|
| EBS root volume | Preserved |
| Operating system | Preserved |
| Installed software | Preserved |
| EBS application data | Preserved |
| Running processes | Stopped |
| RAM contents | Lost during a normal stop |
| Instance ID | Retained |
| Primary private IPv4 address | Retained |
| Automatically assigned public IPv4 address | Normally released and reassigned |

Hibernation and instance-store storage have different behaviours. Hibernation
preserves memory contents to disk where supported, while instance-store volumes
are ephemeral and do not survive a stop. This connects to the earlier EBS
assignment, where persistent block storage was treated as independent of compute.

### 10. Automatically Assigned Public IP vs Elastic IP

An automatically assigned public IPv4 address can change during a normal
stop-start cycle. An allocated and associated Elastic IP can provide a stable
public address.

A normal reboot does not ordinarily change the automatically assigned public IPv4
address, because the instance is not deallocated.

This relates to the previous Terraform Elastic IP allocation assignment: stable
public endpoints should be planned deliberately rather than assumed.

### 11. EC2 Health Checks

| Concept | Meaning |
|---|---|
| Instance lifecycle state | The operational state such as pending, running or stopped. |
| System status check | Monitors the AWS infrastructure supporting the instance. |
| Instance status check | Monitors the operating system and instance-level configuration. |

A running instance is not necessarily a healthy instance. The final evidence
showed the instance running and 2/2 status checks passed.

These checks do not independently confirm full application functionality. An
application can be unhealthy even when the instance and infrastructure checks
pass, so application-level monitoring remains necessary.

### 12. Monitoring Before Right-Sizing

| Metric | Importance |
|---|---|
| CPU utilisation | Processing capacity requirements. |
| Memory utilisation | RAM requirements. |
| CPU credit balance | Burstable instance sustainability. |
| Disk utilisation | Storage capacity requirements. |
| Disk IOPS | Frequency of storage operations. |
| Disk throughput | Storage data transfer requirements. |
| Network traffic | Network capacity requirements. |
| Application latency | User-facing performance. |
| Error rate | Reliability. |
| Peak workload | Capacity during periods of high demand. |

Historical trends are more informative than a single utilisation measurement. A
short sample may miss peak periods, seasonal variation or gradual growth.
Right-sizing decisions should be based on sustained patterns and an agreed
performance margin.

EC2 basic metrics do not expose memory or filesystem utilisation directly.
Additional monitoring, such as the CloudWatch Agent, is generally required for
those metrics.

### 13. FinOps

FinOps is a collaborative discipline for maximising the business value of
technology expenditure, including cloud infrastructure.

| Principle | Meaning |
|---|---|
| Cloud cost visibility | Understand what is being consumed and by whom. |
| Infrastructure cost optimisation | Reduce waste without harming service quality. |
| Resource utilisation | Match capacity to demand. |
| Cost-aware engineering | Consider cost implications during design and operation. |
| Balance | Weigh expenditure against performance and reliability. |

Right-sizing is one practical cloud cost optimisation technique. It should be
combined with tagging, budgets, monitoring and periodic review rather than treated
as a one-off cleanup.

## Verification Summary

| Requirement | Result |
|---|---|
| Existing instance identified | Confirmed |
| Original instance type | `t2.micro` |
| New instance type | `t2.nano` |
| Existing instance retained | Confirmed |
| Final instance state | Running |
| Final status checks | 2/2 passed |
| Initial status checks independently captured | No |
| Illustrative hourly compute cost reduction | 50% |
| Actual realised savings measured | No |
| Official KodeKloud assessment | Not independently confirmed |

## Key Takeaways

- Right-sizing matches capacity to real workload requirements.
- The resize changed an existing instance rather than creating a replacement.
- The instance ID remained unchanged, confirming an in-place resize.
- Stopping an EBS-backed instance preserves persistent storage.
- The stop-start cycle introduces downtime and normally changes an automatically
  assigned public IPv4 address.
- `t2.nano` has the same vCPU count as `t2.micro` but less memory and a lower CPU
  baseline.
- Burstable performance depends on CPU credit accumulation and consumption.
- Vertical scaling changes capacity; horizontal scaling changes instance count.
- A running instance is not automatically a healthy one.
- Status checks do not replace application-level monitoring.
- Right-sizing is a FinOps technique supported by historical utilisation data.

## Skills Acquired

- Amazon EC2 administration.
- Instance type modification.
- Cloud resource right-sizing.
- Vertical scaling.
- Instance lifecycle management.
- CPU credit fundamentals.
- Cloud monitoring fundamentals.
- Cloud cost optimisation.
- FinOps fundamentals.
- Infrastructure health verification.
- Persistent storage awareness.

## Potential CV Achievement

Performed Amazon EC2 instance right-sizing from `t2.micro` to `t2.nano`,
demonstrating a potential 50% reduction in hourly compute costs under the lab's
displayed pricing while verifying instance availability and successful EC2 status
checks.

## Related References

- [AWS Fundamentals](../../resources/aws-fundamentals.md)
- [AWS Day 05 — Create an EBS Volume](../day-05/README.md)
- [AWS Day 06 — EC2 Instance Provisioning](../day-06/README.md)
- [AWS Learning Track](../README.md)
- [Main Portfolio README](../../README.md)
