# Day 07 — EC2 Provisioning with an RSA Key Pair

- **Date:** 1 December 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** Terraform
- **Day:** 07
- **Status:** Configuration prepared and reviewed; deployment not independently verified.

## Business Scenario

The Nautilus DevOps team is incrementally migrating infrastructure to AWS.

The team requires an EC2 instance provisioned through Infrastructure as Code,
together with a newly generated RSA key pair and the existing default security
group.

This assignment introduces interconnected Terraform resources and implicit
dependency management.

## Task Requirements

| Requirement | Value |
|---|---|
| EC2 Name tag | `datacenter-ec2` |
| Amazon Linux AMI | `ami-0c101f26f147fa7fd` |
| Instance type | `t2.micro` |
| Key pair name | `datacenter-kp` |
| Key algorithm | RSA |
| Security group | Existing default security group |
| Working directory | `/home/bob/terraform` |
| Configuration file | `main.tf` |

No additional VPC, subnet or security group creation was required.

## Task Interpretation

The EC2 instance depends on several infrastructure components. Some components
must be newly created, while others already exist.

| Component | Required action |
|---|---|
| EC2 instance | Create |
| RSA cryptographic key pair | Generate |
| AWS key pair registration | Create |
| Amazon Linux AMI | Reference supplied AMI ID |
| Default VPC | Reuse existing infrastructure |
| Default subnet | Reuse available default infrastructure |
| Default security group | Reuse existing resource |

The assignment demonstrates that infrastructure dependencies do not always need
to be created within the same Terraform configuration. Some are references to
existing platform resources, some are supplied identifiers, and some are managed
resources created by Terraform.

## Proposed Final Implementation

The reviewed configuration is preserved in [`main.tf`](main.tf):

```hcl
# Generate a new RSA key pair
resource "tls_private_key" "datacenter-key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Register the public key with AWS
resource "aws_key_pair" "datacenter-kp" {
  key_name   = "datacenter-kp"
  public_key = tls_private_key.datacenter-key.public_key_openssh
}

# Create the EC2 instance
resource "aws_instance" "datacenter-ec2" {
  ami             = "ami-0c101f26f147fa7fd"
  instance_type   = "t2.micro"
  key_name        = aws_key_pair.datacenter-kp.key_name
  security_groups = ["default"]

  tags = {
    Name = "datacenter-ec2"
  }
}
```

This is the reviewed implementation configuration. Successful Terraform
application has not yet been independently demonstrated in the supplied
conversation. Until actual execution evidence is available, the configuration
must not be presented as a successfully deployed environment.

## Implementation Explanation

### Block 1 — Generate RSA Key Pair

```hcl
resource "tls_private_key" "datacenter-key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}
```

| Component | Purpose |
|---|---|
| `tls_private_key` | Cryptographic key generation resource. |
| `datacenter-key` | Local Terraform identifier. |
| `algorithm` | Specifies the cryptographic algorithm. |
| `RSA` | Selected algorithm. |
| `rsa_bits` | Configures the RSA key size. |
| `4096` | Selected key length in bits. |

The resource produces both private and public key material. The private key is
held in Terraform state and the public key can be passed to other resources.

### Block 2 — Register Public Key with AWS

```hcl
resource "aws_key_pair" "datacenter-kp" {
  key_name   = "datacenter-kp"
  public_key = tls_private_key.datacenter-key.public_key_openssh
}
```

Generating a cryptographic key pair and registering its public key with AWS are
distinct operations. The TLS provider creates the key material. AWS then stores
the public key under a named key pair so that EC2 can use it for SSH
authentication.

The `aws_key_pair` resource imports or registers the supplied public key rather
than independently generating a corresponding private key. The private key remains
the one produced by the `tls_private_key` resource.

### Block 3 — Provision EC2 Instance

```hcl
resource "aws_instance" "datacenter-ec2" {
  ami             = "ami-0c101f26f147fa7fd"
  instance_type   = "t2.micro"
  key_name        = aws_key_pair.datacenter-kp.key_name
  security_groups = ["default"]

  tags = {
    Name = "datacenter-ec2"
  }
}
```

| Argument | Purpose |
|---|---|
| `ami` | Selects the supplied Amazon Machine Image. |
| `instance_type` | Configures compute capacity. |
| `key_name` | Associates the registered AWS key pair. |
| `security_groups` | Selects security groups by name for the default VPC approach. |
| `tags` | Applies resource metadata. |

The AMI ID is a string and already identifies the requested Amazon Linux image.
There is no need to query for the latest AMI when the exact required image
identifier has been supplied.

## Standard Terraform Implementation Workflow

The following is the proposed execution workflow. It is not an independently
confirmed execution history.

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
| `terraform init` | Initialises the working directory and downloads required providers. |
| `terraform fmt` | Formats configuration files consistently. |
| `terraform validate` | Checks syntax and internal consistency. |
| `terraform plan` | Previews proposed infrastructure changes. |
| `terraform apply` | Executes the approved changes. |

Expected plan for a fresh Terraform state:

```text
Plan: 3 to add, 0 to change, 0 to destroy.
```

This is an expected result, not actual captured terminal output.

Expected Terraform-managed resources:

```text
aws_instance.datacenter-ec2
aws_key_pair.datacenter-kp
tls_private_key.datacenter-key
```

Expected verification command:

```bash
terraform state list
```

Detailed EC2 state inspection:

```bash
terraform state show aws_instance.datacenter-ec2
```

Expected attributes:

| Attribute | Expected value |
|---|---|
| `ami` | `ami-0c101f26f147fa7fd` |
| `instance_type` | `t2.micro` |
| `key_name` | `datacenter-kp` |
| `security_groups` | `default` |
| Name tag | `datacenter-ec2` |
| `instance_state` | `running` after successful launch |

These values are expectations, not observed Terraform state.

## Technical Knowledge Acquired

### 1. Connecting Terraform Resources

This is the central technical lesson of the assignment.

When one resource requires information from another resource, Terraform can pass
an attribute of the supplying resource into a supported argument of the receiving
resource.

General pattern:

```hcl
argument = resource_type.resource_name.attribute
```

Memory aid:

Arguments receive. Attributes provide. References connect. Dependencies
determine creation order.

Resource B itself does not necessarily become an argument under Resource A. A
supported property or identifier of Resource B is supplied as the value of an
argument in Resource A.

### 2. Arguments vs Attributes

| Argument | Attribute |
|---|---|
| Configuration input | Resource property |
| Describes what the resource requires | Describes information available from the resource |
| Receives a value or expression | Can be inspected or referenced |
| Example: `public_key` | Example: `public_key_openssh` |

```hcl
public_key = tls_private_key.datacenter-key.public_key_openssh
```

| Component | Meaning |
|---|---|
| `public_key` | Receiving resource's argument. |
| `tls_private_key` | Supplying resource's type. |
| `datacenter-key` | Supplying resource's local identifier. |
| `public_key_openssh` | Supplying resource's attribute. |

Some properties can function as both configurable arguments and readable
attributes. For example, `key_name` is set on the key pair and then read back when
the EC2 instance references it.

### 3. Resource A and Resource B Mental Model

When connecting resources, ask:

1. What does Resource A need?
2. Which argument under Resource A accepts that information?
3. Which attribute of Resource B provides the information?
4. Is Resource B being created, or does it already exist?
5. Does the receiving argument expect a string, list, object or another value
   type?

Illustrative example:

```hcl
key_name = aws_key_pair.datacenter-kp.key_name
```

The EC2 instance is Resource A. The AWS key pair is Resource B. The EC2 instance
requires a key pair name, so it receives the `key_name` attribute from the key
pair resource.

### 4. Resource Relationship Reference Table

| Receiving resource | Supplying resource | Receiving argument |
|---|---|---|
| Subnet | VPC | `vpc_id` |
| EC2 instance | Subnet | `subnet_id` |
| EC2 instance | Key pair | `key_name` |
| EC2 instance | Security group | `vpc_security_group_ids` |
| EC2 instance | AMI | `ami` |
| AWS key pair | TLS private key resource | `public_key` |
| Elastic IP | EC2 instance | `instance` |

These are illustrative Terraform relationships. Some services use dedicated
association resources rather than defining relationships directly within either
primary resource.

### 5. Three Ways to Use Infrastructure Dependencies

| Situation | Terraform approach |
|---|---|
| Resource B is created within the configuration | Reference the managed resource's attribute. |
| Resource B already exists and its identifier is known | Supply the known identifier directly. |
| Resource B already exists but its identifier must be discovered | Use a data source. |

Newly managed key pair:

```hcl
key_name = aws_key_pair.datacenter-kp.key_name
```

Known existing AMI:

```hcl
ami = "ami-0c101f26f147fa7fd"
```

Existing default security group:

```hcl
security_groups = ["default"]
```

The assignment does not require creating every dependency. Some components are
outside the scope of the Terraform configuration and are supplied as existing
platform resources.

### 6. Resources vs Data Sources

| Feature | Resource | Data source |
|---|---|---|
| Terraform keyword | `resource` | `data` |
| Main responsibility | Create or manage infrastructure | Retrieve existing information |
| Manages resource lifecycle | Yes | No |
| Example | `aws_instance` | `data.aws_ami` |

Memory aid:

A resource manages something. A data source discovers something.

An existing resource can also be brought under Terraform management through
appropriate import mechanisms, which is different from querying it through a data
source. Import adopts lifecycle management; a data source only reads information.

### 7. AMI ID vs AMI Data Source

An exact AMI ID was provided in the assignment:

```hcl
ami = "ami-0c101f26f147fa7fd"
```

A data source can be useful when dynamically discovering an AMI based on filters,
ownership, architecture and other requirements.

Dynamically selecting the latest image can introduce changes between deployments,
while specifying a fixed image ID supports more predictable image selection. Fixed
identifiers are generally preferable for reproducible infrastructure unless there
is a deliberate image-update process.

AMI IDs are region-specific. The provider region must therefore be compatible with
the supplied AMI.

### 8. Default VPC and Default Security Group

AWS environments may already contain a default VPC and supporting default subnets.
Each VPC has a default security group.

The implemented approach assumes the required default VPC and its subnets remain
available.

| Terraform construct | Purpose |
|---|---|
| `aws_security_group` | Creates and manages a security group. |
| `aws_default_security_group` | Adopts and manages a VPC's existing default security group. |
| `data "aws_security_group"` | Retrieves information about an existing security group. |

Adopting a default security group into Terraform management may modify its rules,
because Terraform will attempt to reconcile the real resource with the
configuration. Today's assignment only requires using the existing group, not
changing its configuration.

### 9. Security Group Names vs IDs

| Argument | Expected value |
|---|---|
| `security_groups` | Security group names for the default VPC approach. |
| `vpc_security_group_ids` | Security group identifiers. |

Today's reviewed configuration uses:

```hcl
security_groups = ["default"]
```

Explicit security group IDs are generally preferred when deploying infrastructure
in specific VPCs, because names are not unique across VPCs and can be ambiguous.

The following is a supplementary production-style example, not part of the
reviewed `main.tf`:

```hcl
data "aws_vpc" "default" {
  default = true
}

data "aws_security_group" "default" {
  name   = "default"
  vpc_id = data.aws_vpc.default.id
}
```

The EC2 instance could then reference the discovered security group using:

```hcl
vpc_security_group_ids = [
  data.aws_security_group.default.id
]
```

This example is illustrative only and was not added to the actual configuration.

### 10. Terraform Lists

```hcl
security_groups = ["default"]
```

Square brackets define a list or tuple expression. The argument supports a
collection of security group names.

Illustrative multiple-value example:

```hcl
security_groups = ["default", "application-sg"]
```

This example assumes those groups already exist and are compatible with the
deployment network.

### 11. Implicit Dependencies

Terraform detects dependencies through resource attribute references. The actual
configuration establishes this relationship:

```text
tls_private_key.datacenter-key
        |
        | public_key_openssh
        v
aws_key_pair.datacenter-kp
        |
        | key_name
        v
aws_instance.datacenter-ec2
```

Terraform determines the correct creation order automatically. The key pair must
be generated before AWS can register its public key. The AWS key pair must be
registered before the EC2 instance can use it.

### 12. Declarative vs Imperative Infrastructure

| Declarative | Imperative |
|---|---|
| Describes the desired infrastructure state | Describes a sequence of operational instructions |
| Terraform configuration | Traditional shell scripts |
| Dependencies determine execution order | Operations generally follow explicit control flow |

Terraform resource blocks do not need to appear in dependency order within
`main.tf`. Even if the EC2 resource were declared before the TLS resource,
Terraform could determine the correct execution order through references.

### 13. Implicit vs Explicit Dependencies

References establish implicit dependencies. Terraform also provides an explicit
dependency mechanism called `depends_on`.

Supplementary example:

```hcl
depends_on = [aws_key_pair.datacenter-kp]
```

This is unnecessary for the reviewed EC2 configuration because the `key_name`
reference already establishes the dependency.

Explicit dependencies should be used when a necessary relationship cannot be
expressed adequately through ordinary references.

### 14. Terraform Providers

The reviewed configuration uses two providers:

| Provider | Responsibility |
|---|---|
| `hashicorp/aws` | Manages AWS EC2 and key pair resources. |
| `hashicorp/tls` | Generates cryptographic key material. |

Terraform initialisation is necessary when introducing additional providers
because `terraform init` discovers, downloads and records the provider plugins
required by the configuration. The provider lock file records the selected
versions for consistent installation.

An unverified `provider.tf` configuration is not reproduced here.

### 15. Terraform Resource Count vs AWS Resource Count

The proposed configuration contains three Terraform resources. However, only two
are AWS infrastructure resources:

- AWS key pair registration.
- EC2 instance.

The TLS private key resource generates cryptographic material through the TLS
provider. Terraform-managed resources are not restricted to cloud infrastructure;
they can represent local files, cryptographic material or other provider-managed
objects.

### 16. RSA Key Pair Security

- RSA is an asymmetric cryptographic algorithm based on a related public and
  private key pair.
- The public key can be distributed and used to verify signatures or authenticate
  a client.
- The private key must remain confidential and should be protected by file
  permissions and secure storage.
- RSA key length determines the size of the modulus; 4096 bits is a large key size
  with a corresponding performance cost.
- SSH uses the key pair so that the client can prove possession of the private key
  without transmitting it.

This relates to the Linux passwordless SSH assignment, where the same public key
concept was implemented through `ssh-keygen` and `ssh-copy-id`.

The Terraform TLS private key resource can store sensitive private key material in
Terraform state. This approach requires particular care outside disposable
learning environments.

No PEM file was created or exported, because the assignment does not require it.

### 17. Terraform State Security

Terraform state can contain sensitive data even when the configuration does not
contain hardcoded credentials.

Protect:

- `terraform.tfstate`.
- `terraform.tfstate.backup`.
- Saved Terraform plan files.
- Private key files.
- Sensitive variable files.

Marking an attribute as sensitive does not necessarily prevent its storage in
state. The value may be redacted from CLI output while still being written to the
state file.

Production environments require appropriate state encryption, access controls and
secure credential management. The repository's `.gitignore` excludes state files,
backups, plans and sensitive variable files, and excludes private key file types.

### 18. Reusing Knowledge from Previous Assignments

| Previous assignment | Application in today's configuration |
|---|---|
| RSA key pair creation | Generate and register an RSA public key. |
| EC2 console provisioning | Understand AMI, instance type and instance configuration. |
| Security group creation | Associate existing network security controls. |
| VPC provisioning | Understand the underlying network environment. |
| Elastic IP allocation | Understand optional resource relationships. |
| Arguments and attributes | Connect Terraform resources. |
| Passwordless SSH | Understand authentication keys. |
| EC2 right-sizing | Understand instance capacity and workload requirements. |

Individual infrastructure concepts combine into a complete provisioning workflow.
The EC2 instance is not an isolated object: it depends on an image, a key pair, a
network placement and a security group, some of which Terraform creates and some
of which it references.

## Verification Summary

| Requirement | Current status |
|---|---|
| Correct EC2 resource type | Configuration reviewed |
| Required AMI | Configuration reviewed |
| Instance type | Configuration reviewed |
| Name tag | Configuration reviewed |
| RSA generation | Configuration reviewed |
| AWS key pair registration | Configuration reviewed |
| Key pair reference | Configuration reviewed |
| Default security group selection | Configuration reviewed |
| Provider region verified | Not independently confirmed |
| Default VPC availability verified | Not independently confirmed |
| Terraform apply successful | Not yet independently confirmed |
| Terraform state verified | Not yet independently confirmed |
| Official KodeKloud assessment | Not independently confirmed |

This assignment is marked as configuration prepared and reviewed rather than
verified deployment completed. The verification section should be updated when
actual execution evidence becomes available.

## Key Takeaways

- Terraform resources can pass attributes into other resources' arguments.
- References create implicit dependencies and determine creation order.
- Arguments receive values; attributes provide values.
- A known identifier can be supplied directly when the resource already exists.
- A data source discovers existing information but does not manage a lifecycle.
- The AWS key pair registers public key material; the TLS resource generates it.
- `security_groups` accepts names, while `vpc_security_group_ids` accepts IDs.
- Explicit dependencies are usually unnecessary when references already exist.
- Additional providers require initialisation and version locking.
- Terraform state can contain sensitive private key material and must be
  protected.

## Skills Developed

- Terraform Infrastructure as Code.
- Multi-resource configuration.
- AWS EC2 provisioning configuration.
- RSA cryptographic key generation.
- AWS public key registration.
- Resource dependencies.
- Terraform arguments and attributes.
- Data source fundamentals.
- Existing infrastructure discovery.
- Security group association.
- Declarative infrastructure management.
- Terraform provider management.
- Sensitive state management.

## Potential CV Achievement

After successful deployment and verification: provisioned interconnected AWS
infrastructure using Terraform, integrating RSA key generation, EC2 instance
configuration, existing network security resources and implicit dependency
management.

This achievement should not be presented as completed until deployment is verified.

## Related References

- [Terraform Fundamentals](../../resources/terraform-fundamentals.md)
- [AWS Fundamentals](../../resources/aws-fundamentals.md)
- [Terraform Day 03 — Create an AWS VPC Using Terraform](../day-03/README.md)
- [Terraform Day 06 — Dual-Stack VPC with Amazon-Provided IPv6](../day-06/README.md)
- [AWS Day 06 — EC2 Instance Provisioning](../../aws/day-06/README.md)
- [Linux Day 07 — Passwordless SSH Authentication](../../linux-devops/day-07/README.md)
- [Terraform Learning Track](../README.md)
- [Main Portfolio README](../../README.md)
