# Linux and System Administration

This track covers Linux and system administration assignments from the 100 Days
of DevOps challenge and related KodeKloud Engineer tasks.

## Assignments

| Day | Assignment | Main concepts | Status |
|---|---|---|---|
| [01](day-01/README.md) | Linux User Setup with a Non-Interactive Shell | Service accounts, login shells | Implemented |
| [02](day-02/README.md) | Temporary Linux User with Account Expiration | Account expiration, lifecycle | Verified |
| [03](day-03/README.md) | Disable Direct Root SSH Login Across Multiple Servers | OpenSSH, access control | Implemented |
| [04](day-04/README.md) | Bash Script Execution Permissions | chmod, least privilege | Verified |
| [05](day-05/README.md) | SELinux Installation and Configuration | SELinux, MAC, package management | Verified |
| [06](day-06/README.md) | Cron Job Scheduling Across Application Servers | Cron, systemd, package management | Implemented |
| [07](day-07/README.md) | Passwordless SSH Authentication from a Jump Host | SSH keys, ED25519, public key authentication | Implemented |
| [08](day-08/README.md) | System-Wide Ansible Installation | Ansible, pip3, version pinning, PATH, symbolic links | Verified |
| [09](day-09/README.md) | MariaDB Service Troubleshooting and Recovery | systemd diagnostics, ownership, sockets, SQL verification | Verified |
| [10](day-10/README.md) | Automated Website Backup and Remote Storage | Bash automation, ZIP archives, ED25519 SSH, SCP, SHA-256 integrity | Verified |

Status meanings:

- **Verified** — the configuration was confirmed by recorded terminal output.
- **Implemented** — the implementation is documented, but complete independent
  verification or the official assessment result was not available.

## Scope

Typical topics in this track include:

- User and group management.
- File ownership and permissions.
- SSH access and hardening.
- Systemd service management, preparation stages and diagnostics.
- Database service administration and incident recovery.
- Storage, cron and process management.
- Basic networking, socket inspection and troubleshooting.
- Filesystem ownership and permission analysis.
- Python package management and system-wide command accessibility.
- Configuration management with Ansible.
- Backup automation, archive creation, secure remote transfer and integrity
  verification.
- SSH public-key authentication for unattended automation.

## Reference Material

- [Linux Command Reference](../resources/linux-command-reference.md)
- [Linux Administration Fundamentals](../resources/linux-administration-fundamentals.md)
- [Ansible Fundamentals](../resources/ansible-fundamentals.md)

## Notes

Each assignment lives in its own `day-NN/` directory with a `README.md` and any
relevant scripts. Return to the [main README](../README.md) for the full portfolio.
