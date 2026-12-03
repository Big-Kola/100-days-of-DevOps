# Terraform and Infrastructure as Code

This track covers Terraform assignments, from core workflow through to modules,
state management and AWS provisioning.

## Assignments

| Task | Assignment | Main concepts | Status |
|---|---|---|---|
| [03](day-03/README.md) | Create an AWS VPC Using Terraform | VPC, IPv4 CIDR planning, resources, state | Verified |
| [04](day-04/README.md) | Create a VPC with a Specified CIDR Block | VPC, specified CIDR, plan attributes, state | Verified |
| [06](day-06/README.md) | Dual-Stack VPC with Amazon-Provided IPv6 | IPv6, dual-stack VPC, arguments and attributes, state | Verified |
| [07](day-07/README.md) | EC2 Provisioning with an RSA Key Pair | Resource relationships, key pairs, implicit dependencies, state security | Implemented |
| [08](day-08/README.md) | Create an AMI from an Existing EC2 Instance | Data sources, AMIs, EBS snapshots, state verification | Verified |

## Scope

Typical topics in this track include:

- Providers and the Terraform workflow.
- Resources, arguments and dependencies.
- Variables, locals and outputs.
- Data sources and meta-arguments.
- Remote state and backends.
- Modules and reusable configuration.
- IPv4 and IPv6 CIDR planning, including dual-stack VPCs.
- Provisioning AWS infrastructure with Terraform.
- Existing infrastructure discovery with data sources.
- Machine image creation, snapshot awareness and state verification.

## Notes

Assignment directories contain the actual `.tf` files alongside the README where
they are safe to publish. State files and variable files containing sensitive
values are excluded by `.gitignore`. Status reflects implementation and state
verification; official platform assessment results are noted in each assignment
where available. Return to the [main README](../README.md).
