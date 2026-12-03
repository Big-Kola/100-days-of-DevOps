# Day 08 — Create an AMI from an Existing EC2 Instance

- **Date:** 3 December 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** Terraform
- **Day:** 08
- **Status:** Verified AMI creation and availability; source instance post-apply lifecycle not independently inspected.

## Business Scenario

The Nautilus DevOps team is incrementally migrating infrastructure to AWS.

The team required a reusable Amazon Machine Image created from an existing EC2
instance. This image could subsequently support repeatable infrastructure
provisioning using the captured machine environment.

The assignment demonstrates how Terraform data sources can discover existing
infrastructure and provide information to newly managed resources.

## Task Requirements

| Requirement | Value |
|---|---|
| Source EC2 instance | `xfusion-ec2` |
| Required AMI name | `xfusion-ec2-ami` |
| Required AMI state | `available` |
| Implementation method | Terraform |
| Working directory | `/home/bob/terraform` |
| Required configuration file | `main.tf` |

No additional Terraform configuration file was created for this assignment.

## Task Interpretation

The task required an AMI, not another running EC2 instance. The source machine
already existed and was identified by its `Name` tag.

Two Terraform constructs were therefore appropriate:

1. A data source to discover the existing EC2 instance and retrieve its ID.
2. A resource to create and manage the new AMI from that instance.

The data source does not take ownership of the existing instance. It performs a
lookup. The AMI resource is the new infrastructure that Terraform manages.

## Initial Environment

The supplied `main.tf` contained an EC2 resource declaration:

```hcl
resource "aws_instance" "ec2" {
  ami           = "ami-0c101f26f147fa7fd"
  instance_type = "t2.micro"

  vpc_security_group_ids = [
    "<existing-security-group-id>"
  ]

  tags = {
    Name = "xfusion-ec2"
  }
}
```

The security group identifier has been redacted for documentation.

The initial configuration represented the source instance. The assignment
required creating an AMI from the existing instance rather than intentionally
provisioning another instance.

The source instance's initial Terraform state ownership was not independently
inspected in the supplied evidence. It should not be assumed either that the
instance was unmanaged by Terraform or that it was already managed by this exact
configuration.

## Final Implemented Configuration

The final configuration used for this assignment is preserved in
[`main.tf`](main.tf):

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

  tags = {
    Name = "xfusion-ec2-ami"
  }
}
```

The Terraform resource identifiers were not renamed. Hyphens are valid in
Terraform identifiers, and the identifiers used in the lab are preserved for
accuracy.

The data source retrieves information about the source instance using its `Name`
tag. The AMI resource consumes the retrieved EC2 instance ID and creates the
required machine image.

## Important Terraform State Safety Consideration

This is a separate production consideration rather than part of the successful
lab execution.

If an EC2 instance is already managed in the current Terraform state, deleting its
resource declaration can cause Terraform to plan its destruction. Terraform
compares the configuration with state and may interpret the absence of a managed
resource block as a request to remove the corresponding infrastructure.

Therefore, replacing an existing resource block with a data source is only
appropriate when the source instance is not managed by that configuration, or when
its management relationship has been deliberately and safely addressed.

If the existing EC2 instance is already represented by a managed resource,
directly referencing its ID may be sufficient:

```hcl
source_instance_id = aws_instance.ec2.id
```

This is an alternative conceptual approach, not the final configuration used in
today's assignment.

Managed infrastructure should not be removed from configuration without reviewing
Terraform state and the proposed plan. The plan should be inspected for any
unintended destruction before approval.

The successful AMI creation was verified, but the original EC2 instance's
post-apply lifecycle and initial Terraform state ownership were not independently
captured.

## Configuration Explanation

### Block 1 — Discover the Existing EC2 Instance

```hcl
data "aws_instance" "ec2" {
  filter {
    name   = "tag:Name"
    values = ["xfusion-ec2"]
  }
}
```

| Component | Purpose |
|---|---|
| `data` | Declares a Terraform data source. |
| `aws_instance` | Specifies the AWS resource type to retrieve. |
| `ec2` | Local data source identifier. |
| `filter` | Defines a search condition. |
| `name` | Identifies the AWS filter field. |
| `tag:Name` | Searches using the EC2 `Name` tag. |
| `values` | Specifies acceptable matching values. |
| `xfusion-ec2` | Required `Name` tag value. |

The data source must identify exactly one appropriate EC2 instance. An EC2 `Name`
tag is not necessarily unique across a region or account. Additional filters, such
as a VPC, subnet, state or instance ID, may be required when multiple instances
share the same name.

A lookup by tag is convenient when the instance is known by a human-readable
name. It is less precise than a unique instance identifier, so the filter design
must match the operational environment.

### Block 2 — Create the AMI

```hcl
resource "aws_ami_from_instance" "xfusion-ec2-ami" {
  name               = "xfusion-ec2-ami"
  source_instance_id = data.aws_instance.ec2.id

  tags = {
    Name = "xfusion-ec2-ami"
  }
}
```

| Component | Purpose |
|---|---|
| `aws_ami_from_instance` | Creates an AMI from an existing EC2 instance. |
| `xfusion-ec2-ami` | Local Terraform resource identifier. |
| `name` | Sets the actual AMI registration name. |
| `source_instance_id` | Identifies the source EC2 instance. |
| `tags` | Applies resource metadata. |
| `Name` | Human-readable identification tag. |

The AMI registration name and the `Name` tag are distinct properties, even though
both use the same value in this assignment. The registration name is part of the
AMI's identity in AWS; the tag is optional metadata used for search and
governance.

### Block 3 — Establish the Resource Relationship

```hcl
source_instance_id = data.aws_instance.ec2.id
```

| Component | Meaning |
|---|---|
| `source_instance_id` | Argument required by the AMI resource. |
| `data` | Indicates a data source reference. |
| `aws_instance` | Data source type. |
| `ec2` | Local data source identifier. |
| `id` | Retrieved EC2 instance identifier. |

Relationship diagram:

```text
Existing EC2 instance
     xfusion-ec2
          ↓
Terraform aws_instance data source
          ↓
Retrieve instance ID
          ↓
source_instance_id argument
          ↓
aws_ami_from_instance resource
          ↓
New AMI: xfusion-ec2-ami
```

The reference establishes an implicit dependency. Terraform must resolve the
instance ID before it can create the AMI.

## Terraform Implementation and Verification

### Step 1 — Configuration Preparation

The configuration was prepared in:

```text
/home/bob/terraform/main.tf
```

The existing provider configuration was retained. Confidential provider
configuration is not reproduced in this repository.

### Step 2 — Standard Terraform Workflow

The normal Terraform workflow is included as reference material:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

| Command | Purpose |
|---|---|
| `terraform init` | Initialises the working directory and downloads required providers. |
| `terraform fmt` | Formats configuration files consistently. |
| `terraform validate` | Checks syntax and internal consistency. |
| `terraform plan` | Previews proposed infrastructure changes. |
| `terraform apply` | Executes the approved changes. |

Actual plan output was not independently captured for every command, so no
fabricated terminal output is presented.

The plan should be reviewed carefully to ensure that:

- The requested AMI will be created.
- No unintended EC2 instance will be created.
- No existing source instance will be destroyed.
- No unnecessary infrastructure modifications are introduced.

### Step 3 — Inspect the Created AMI Resource

The actual recorded verification command was:

```bash
tf state show aws_ami_from_instance.xfusion-ec2-ami
```

`tf` was the Terraform command shorthand available in the lab.

The state inspection confirmed that the new AMI existed in Terraform state.
Meaningful observed attributes are preserved below, with generated resource
identifiers redacted:

| Attribute | Observed value |
|---|---|
| `architecture` | `x86_64` |
| `boot_mode` | `uefi` |
| `name` | `xfusion-ec2-ami` |
| `image_type` | `machine` |
| `ena_support` | `false` |
| `manage_ebs_snapshots` | `true` |
| `public` | `false` |
| `root_device_name` | `/dev/sda1` |
| `id` | Generated AMI ID |
| `source_instance_id` | Existing EC2 instance ID |
| `root_snapshot_id` | Generated EBS snapshot ID |
| `arn` | AMI resource ARN in `us-east-1` |

Several optional or computed fields were `null`. In general, `null` indicates that
a value is unset, unavailable or not applicable in the displayed provider context.
No unsupported meaning is assigned to individual `null` fields.

Terraform state inspection proves what Terraform recorded for the managed
resource. It is useful evidence of creation, but it does not necessarily expose
every live service property.

### Step 4 — Verify Actual AMI Availability

Terraform state inspection established that the AMI had been created, but the
displayed attributes did not explicitly show its current availability state.

The AWS CLI was therefore used for direct API verification. The actual command
structure is documented with the generated AMI ID replaced by a placeholder:

```bash
aws ec2 describe-images \
  --image-ids <created-ami-id> \
  --region us-east-1 \
  --query 'Images[0].State' \
  --output text
```

Actual verified output:

```text
available
```

| Component | Purpose |
|---|---|
| `aws` | AWS command-line interface. |
| `ec2` | Selects the Amazon EC2 service. |
| `describe-images` | Retrieves AMI metadata. |
| `--image-ids` | Restricts the request to the specified AMI. |
| `--region` | Selects the AWS region. |
| `--query` | Filters the returned response using JMESPath. |
| `Images[0].State` | Retrieves the first returned image's state. |
| `--output text` | Displays the result in text format. |

This directly confirmed that the AMI reached the `available` state required by the
assignment.

The actual generated AMI ID, source instance ID and snapshot ID are not published.

## Technical Knowledge Acquired

### 1. Amazon Machine Images

AMI stands for Amazon Machine Image. An AMI provides the information required to
launch an EC2 instance using a particular machine image.

An EBS-backed AMI can include references to snapshots containing captured
operating system files, installed software and persistent data from included
volumes. It also carries launch-related metadata such as architecture, root device
mapping and virtualisation information.

An AMI is not simply a running EC2 instance. It is a reusable image from which
instances can be launched.

### 2. EC2 Instance vs AMI

| EC2 instance | AMI |
|---|---|
| Running or stopped virtual machine. | Reusable machine image. |
| Executes operating system and applications. | Provides a basis for launching instances. |
| Has allocated computing resources when running. | Does not itself execute applications. |
| Has an instance identifier. | Has an AMI identifier. |

Creating an AMI does not automatically launch another EC2 instance.

### 3. The Reverse Relationship Between AMI and EC2

This was an important learning concept.

Previous assignment:

```text
Existing AMI → New EC2 instance
```

Today's assignment:

```text
Existing EC2 instance → New AMI
```

The relationship depends on the operation being performed. When launching an
instance, the EC2 resource consumes an AMI identifier. When capturing an existing
machine image, the AMI resource consumes a source instance identifier.

### 4. AMI vs EBS Snapshot

| AMI | EBS snapshot |
|---|---|
| Machine image used for launching EC2 instances. | Point-in-time representation of EBS volume data. |
| Contains launch-related metadata. | Represents volume contents. |
| Can reference one or more snapshots. | Can support creation of EBS volumes. |
| Supports machine recreation. | Supports storage recovery. |

EBS-backed AMIs generally rely on EBS snapshots. An AMI and a snapshot are related
but not identical AWS resources.

### 5. Creating Multiple Instances from One AMI

```text
Original EC2 instance
          ↓
Create machine image
          ↓
Reusable AMI
    ├── New EC2 instance 1
    ├── New EC2 instance 2
    ├── New EC2 instance 3
    ├── New EC2 instance 4
    └── New EC2 instance 5
```

Benefits include:

- Deployment consistency.
- Reduced manual configuration.
- Repeatable machine provisioning.
- Faster infrastructure recovery.
- Standardised machine environments.

Instance-specific settings, external dependencies, network configuration and
runtime state may still require separate configuration. An AMI does not
automatically reproduce the surrounding VPC, security groups, IAM role, DNS
records or application data held elsewhere.

### 6. Golden Images

A golden image is a standardised, approved machine image used as a basis for
repeatable deployments.

Relevant practices include:

- Operating system baselines.
- Installed dependencies.
- Security hardening.
- Approved software versions.
- Image version management.
- Automated image-building pipelines.

The lab's AMI was created from an existing instance and was not claimed to be
hardened or approved for production.

### 7. Image Consistency and Reboot Behaviour

AWS may reboot the source instance during AMI creation, depending on the selected
configuration. This supports filesystem consistency by reducing the chance of
capturing in-flight writes.

Relevant distinctions include:

- **Filesystem consistency** — the captured filesystem is coherent.
- **Application consistency** — application state and data are captured in a
  recoverable state.
- **In-flight writes** — operations in progress may not be captured cleanly.
- **Crash-consistent images** — similar to a sudden power loss.
- **Application-consistent images** — coordinated with the application and often
  require application-specific preparation.
- **Maintenance planning** — image creation should be scheduled with workload
  impact in mind.
- **No-reboot options** — may reduce disruption but can carry consistency
  trade-offs.

The original source instance's reboot behaviour was not independently captured, so
no claim is made that it rebooted.

An AMI does not preserve live RAM contents or running process state as an ordinary
machine image.

### 8. Terraform Resources vs Data Sources

| Resource | Data source |
|---|---|
| Creates or manages infrastructure. | Retrieves existing information. |
| Participates in managed lifecycle operations. | Performs a lookup. |
| Uses the `resource` keyword. | Uses the `data` keyword. |
| Example: `aws_ami_from_instance`. | Example: `data.aws_instance`. |

Memory aid: a resource manages something; a data source discovers something.

Querying existing infrastructure does not automatically import it into Terraform's
managed lifecycle.

### 9. Terraform Data Source Filters

The difference between the relevant terms is important:

- A filter field name identifies what property is being searched.
- Filter values identify acceptable matches.
- A resource `Name` tag is human-readable metadata.
- A resource identifier uniquely identifies an AWS resource.
- An AMI identifier identifies a machine image.
- An EC2 instance identifier identifies a virtual machine instance.

```hcl
filter {
  name   = "tag:Name"
  values = ["xfusion-ec2"]
}
```

The filter name identifies the property being searched. The values list identifies
acceptable matches. Filters should follow the underlying AWS API's supported
filter names.

### 10. Why Discover the Instance ID Dynamically?

| Hardcoded instance ID | Data source lookup |
|---|---|
| References a predetermined identifier. | Discovers an instance using defined criteria. |
| Simple when the ID is known. | Useful when discovery is required. |
| Requires updating the identifier when the instance changes. | Can retrieve the currently matching instance. |
| Explicitly identifies a particular instance. | Depends on filter uniqueness and correctness. |

Dynamic discovery is not always superior. Hardcoded IDs or managed-resource
references can be preferable when exact resource identity is important.

### 11. Arguments, Attributes and References

General Terraform reference pattern:

```hcl
data.<data_source_type>.<local_identifier>.<attribute>
```

Implemented example:

```hcl
data.aws_instance.ec2.id
```

Receiving resource relationship:

```hcl
source_instance_id = data.aws_instance.ec2.id
```

This relates to the earlier EC2 and RSA key pair assignment.

Memory aid: arguments receive, attributes provide, references connect, and
dependencies determine execution order.

### 12. Managed Resource References vs Data Source References

| Reference | Meaning |
|---|---|
| `aws_instance.ec2.id` | ID attribute of a managed EC2 resource. |
| `data.aws_instance.ec2.id` | ID retrieved by an EC2 data source. |

A data source is not required when the desired source instance is already
correctly represented by a managed resource in the same configuration.

### 13. Terraform Implicit Dependencies

The AMI resource depends on the data source result. Terraform must resolve the
source instance ID before it can create the requested AMI.

Declaration order in `main.tf` does not ordinarily determine execution order.
Terraform builds a dependency graph from references and orders operations
accordingly.

### 14. Terraform State Ownership and Lifecycle Safety

- **Terraform state** maps configuration addresses to real infrastructure.
- **Managed resource addresses** identify resources Terraform believes it owns.
- **Resource creation** adds new infrastructure and records it in state.
- **Resource destruction** removes infrastructure when configuration or state
  indicates removal.
- **Data source lookups** read information without taking ownership.
- **Infrastructure ownership** determines which tool is responsible for lifecycle
  changes.
- **Importing existing resources** brings them under Terraform management.
- **Removing managed resource declarations** can cause Terraform to plan
  destruction.

The plan should always be checked for unintended destruction when modifying an
existing configuration.

### 15. AMI Registration Name vs Name Tag

| Property | Purpose |
|---|---|
| `name` | Actual AMI registration name. |
| `tags.Name` | Optional human-readable resource metadata. |
| Terraform local identifier | Address used within Terraform configuration. |

All three use the same descriptive value in this assignment, but they represent
different concepts.

### 16. AMI Lifecycle States

| State | Meaning |
|---|---|
| `pending` | Image creation is still in progress. |
| `available` | Image is ready for use. |
| `failed` | Image creation failed. |

Other states exist and should be checked against official AWS documentation.
Successful resource creation should be followed by operational state verification,
which is why the AWS CLI query was used after the Terraform state inspection.

### 17. AMI Architecture and Boot Mode

The observed attributes were:

```text
architecture = x86_64
boot_mode = uefi
```

- **CPU architecture** describes the instruction set expected by the image.
- **x86-64** is the 64-bit x86 architecture; **ARM64** is a different
  architecture.
- **Firmware and boot mechanisms** determine how the instance starts.
- **UEFI** is a modern firmware interface and boot mechanism.
- **Instance type compatibility** must be considered because not every instance
  type supports every architecture or boot mode.

Not all AMIs work with all EC2 instance types.

### 18. Root Device and Root Snapshot

Observed attributes:

```text
root_device_name = /dev/sda1
root_snapshot_id = <generated-snapshot-id>
```

- The **root storage device** contains the operating system.
- **Operating system files** are captured through the root volume.
- **EBS snapshots** provide the stored representation of the volume data.
- **Machine image block device mappings** describe how volumes are attached at
  launch.

Linux guest device naming may differ from the requested block device mapping on
some instance platforms. The observed root device name is a report from the
provider, not a universal device path for every guest.

### 19. AMI Public vs Private Visibility

The created AMI reported:

```text
public = false
```

The AMI was not publicly shared.

Relevant concepts include:

- Private machine images.
- AMI launch permissions.
- Image sharing.
- Risks of exposing images containing sensitive machine data.

Private visibility does not necessarily establish that no specific accounts have
sharing permissions. Launch permissions should be reviewed separately when image
sharing is a concern.

### 20. ENA Support

ENA stands for Elastic Network Adapter.

The observed AMI attribute was:

```text
ena_support = false
```

Enhanced networking can provide higher network performance on supported instance
types. The observed value indicates that ENA support was not enabled in the AMI
metadata. It does not imply that the instance lacked all network functionality.

### 21. Snapshot Lifecycle Management

The observed attribute was:

```text
manage_ebs_snapshots = true
```

This relates to the Terraform AWS provider's handling of the snapshots associated
with an AMI created from an instance. The precise lifecycle behaviour should be
verified against the applicable provider documentation.

AMI deregistration and snapshot deletion are separate lifecycle concerns. Actual
cleanup behaviour depends on the resource configuration and provider behaviour.
Removing an AMI does not automatically imply that every associated snapshot is
removed in every workflow.

### 22. AWS Resource IDs and ARNs

| Identifier | Purpose |
|---|---|
| EC2 instance ID | Identifies an EC2 instance. |
| AMI ID | Identifies an Amazon Machine Image. |
| Snapshot ID | Identifies an EBS snapshot. |
| ARN | AWS resource name used for identification and policy contexts. |
| `Name` tag | Human-readable metadata. |
| Terraform resource address | Identifies a resource within Terraform. |

Actual generated lab identifiers are not published. Placeholders are used where
command structure requires an identifier.

### 23. Terraform State Verification vs AWS API Verification

| Terraform state | AWS API |
|---|---|
| Shows Terraform's recorded resource information. | Retrieves resource information through the service API. |
| Useful for identifying managed resources. | Useful for verifying live operational properties. |
| May not expose every service property. | Can expose additional service metadata. |
| Depends on state freshness. | Reflects the queried service response. |

The AWS CLI availability check was valuable because it directly queried the live
AMI state instead of relying only on recorded Terraform attributes.

### 24. AWS CLI Queries and JMESPath

```text
Images[0].State
```

This expression selects the `State` property from the first image in the returned
`Images` collection.

Relevant concepts include:

- JSON objects.
- Collections.
- Array indexing.
- Nested attributes.
- Query filtering.
- Output formatting.

Array indexing relates to previously learned YAML sequence and Terraform
collection concepts.

### 25. Regional Nature of AMIs

AMI identifiers are region-specific. The verification command targeted
`us-east-1`.

Launching an instance from an AMI in another region generally requires an
appropriate image available in that region, such as a copied image. An AMI ID
should not be assumed to work in every region.

### 26. AMI Security and Production Considerations

Relevant considerations include:

- Sensitive files embedded in machine images.
- Application configuration secrets.
- SSH credentials.
- Image encryption and snapshot encryption.
- Sharing permissions.
- Security patch management.
- Image versioning.
- Image retention.
- Storage costs.
- Source instance consistency.
- Approved maintenance windows.

These measures were not configured in the training assignment and should not be
claimed as implemented.

### 27. AMIs, Backups and Disaster Recovery

This relates to today's AWS termination protection assignment.

- Termination protection prevents certain accidental resource deletions.
- An AMI can support machine recreation.
- EBS snapshots support storage recovery.
- A comprehensive recovery strategy may require all these mechanisms together
  with application-specific backup procedures.

Protection, image capture and backups address different failure modes and should
not be treated as interchangeable.

## Verification Summary

| Requirement | Result |
|---|---|
| Existing instance discovered through data source | Configuration implemented |
| New AMI created | Confirmed by Terraform state |
| AMI name | `xfusion-ec2-ami` |
| Source instance ID recorded | Confirmed |
| Generated AMI ID | Confirmed |
| Root snapshot ID | Confirmed |
| AMI architecture | `x86_64` |
| AMI boot mode | `uefi` |
| AMI public visibility | `false` |
| AWS region | `us-east-1` |
| Actual AMI state | `available` |
| Source instance post-apply state | Not independently inspected |
| Launch test using new AMI | Not performed |
| Official KodeKloud assessment | Not independently captured |

## Key Takeaways

- A data source discovers existing infrastructure without taking ownership.
- An AMI can be created from an existing instance using its instance ID.
- A Terraform reference creates an implicit dependency between the lookup and the
  AMI resource.
- Terraform state confirms the managed resource, while the AWS API confirms its
  live operational state.
- The AMI registration name, the `Name` tag and the Terraform identifier are
  different concepts.
- AMI identifiers are region-specific.
- `public = false` does not by itself prove that no account-specific sharing
  exists.
- Source instance reboot behaviour and application consistency were not
  independently verified.
- Removing a managed EC2 resource block can cause Terraform to plan destruction.
- AMIs support recreation, but they are not a complete application backup
  strategy.

## Skills Acquired

- Terraform data sources.
- Existing infrastructure discovery.
- AWS EC2 image management.
- AMI creation.
- EBS snapshot fundamentals.
- Terraform resource references.
- Implicit dependency management.
- Terraform state inspection.
- AWS CLI verification.
- JMESPath query filtering.
- Machine image lifecycle management.
- Repeatable infrastructure deployment.
- Disaster recovery fundamentals.

## Potential CV Achievement

Created and verified reusable Amazon Machine Images from existing EC2
infrastructure using Terraform data sources and resource references, validating
image availability through Terraform state inspection and AWS CLI queries.

## Related References

- [Terraform Fundamentals](../../resources/terraform-fundamentals.md)
- [AWS Fundamentals](../../resources/aws-fundamentals.md)
- [Terraform Day 03 — Create an AWS VPC Using Terraform](../day-03/README.md)
- [Terraform Day 06 — Dual-Stack VPC with Amazon-Provided IPv6](../day-06/README.md)
- [Terraform Day 07 — EC2 Provisioning with an RSA Key Pair](../day-07/README.md)
- [AWS Day 06 — EC2 Instance Provisioning](../../aws/day-06/README.md)
- [AWS Day 08 — Enable EC2 Stop Protection](../../aws/day-08/README.md)
- [AWS Day 09 — Enable EC2 Termination Protection](../../aws/day-09/README.md)
- [Terraform Learning Track](../README.md)
- [Main Portfolio README](../../README.md)
- [Terraform data sources](https://developer.hashicorp.com/terraform/language/data-sources)
- [Terraform state](https://developer.hashicorp.com/terraform/language/state)
- [AWS provider: aws_instance data source](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/instance)
- [AWS provider: aws_ami_from_instance resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ami_from_instance)
- [AWS CLI describe-images](https://docs.aws.amazon.com/cli/latest/reference/ec2/describe-images.html)
- [Amazon Machine Images](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/AMIs.html)
- [JMESPath](https://jmespath.org/)
