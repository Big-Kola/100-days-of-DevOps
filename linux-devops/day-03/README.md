# Day 03 — Disable Direct Root SSH Login Across Multiple Servers

- **Date:** 26 November 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** 100 Days of DevOps

## Business Scenario

Following a security audit, the xFusionCorp Industries security team introduced
new security requirements restricting direct root SSH access across its
application servers.

The organisation wanted administrators to connect using individual authorised
accounts rather than directly authenticating as the root user.

This configuration reduces the attack surface associated with direct privileged
access and supports improved accountability for administrative operations.

## Task Requirements

Disable direct root SSH login on all three application servers within the Stratos
Datacenter.

| Server | Hostname | Authorised connection account |
|---|---|---|
| App Server 1 | `stapp01` | `tony` |
| App Server 2 | `stapp02` | `steve` |
| App Server 3 | `stapp03` | `banner` |

Apply the configuration to the running SSH service on each server.

## Task Interpretation

The root account has unrestricted administrative privileges on a conventional
Linux system.

Allowing direct root SSH authentication creates unnecessary exposure because an
attacker who successfully authenticates as root immediately obtains
administrative privileges.

The appropriate solution is to disable direct root login through the OpenSSH
server configuration.

Administrators should instead authenticate using individual accounts and elevate
their privileges using `sudo` when authorised.

This does not disable the root account itself or prevent legitimate
administrative operations.

## Implementation

The workflow below uses the command set recorded during the assignment.
Configuration validation is deliberately placed before the service restart as
the recommended safe engineering sequence.

> This reordered workflow should not be read as a verbatim terminal history.

### Step 1 — Connect to the respective servers

From the jump host:

```bash
ssh tony@stapp01
```

```bash
ssh steve@stapp02
```

```bash
ssh banner@stapp03
```

The servers were accessed individually.

### Step 2 — Back up the SSH configuration

```bash
sudo mkdir -p /backup/ssh_config_backup
```

Creates a dedicated directory for storing the SSH configuration backup.

```bash
sudo cp /etc/ssh/sshd_config /backup/ssh_config_backup/sshd_config.bak
```

Copies the SSH server configuration into the backup directory.

```bash
ls -l /backup/ssh_config_backup/
```

Displays detailed information about the backup file.

| Command | Purpose |
|---|---|
| `mkdir` | Creates a directory. |
| `-p` | Creates missing parent directories and avoids errors if the target already exists. |
| `cp` | Copies files. |
| `ls -l` | Displays detailed file information, including ownership and permissions. |

Configuration backups support rollback planning when modifying critical system
services.

A recommended production practice is to preserve the original known-good backup
and avoid overwriting it during subsequent configuration changes.

### Step 3 — Modify the SSH server configuration

```bash
sudo vi /etc/ssh/sshd_config
```

The `vi` command opens the SSH server configuration file in a terminal-based text
editor.

Search for the configuration directive:

```vim
/PermitRootLogin
```

Configure the active directive as:

```text
PermitRootLogin no
```

Ensure that the directive is not commented out and that no applicable
configuration overrides permit direct root login.

Save and exit the editor:

```vim
:wq
```

### Step 4 — Validate the configuration syntax

```bash
sudo sshd -t
```

The `-t` option tests the SSH daemon configuration for validity.

A successful syntax check normally produces no output.

Configuration validation should always be performed before restarting a critical
service.

### Step 5 — Verify the effective configuration

```bash
sudo sshd -T | grep permitrootlogin
```

- `sshd -T` displays the effective global SSH server configuration.
- The pipe operator `|` passes the output of the first command into the second
  command.
- `grep permitrootlogin` filters the output to the relevant configuration
  directive.

Expected result:

```text
permitrootlogin no
```

Applicable conditional `Match` blocks should also be considered when verifying
user-specific configuration.

### Step 6 — Restart the SSH service

```bash
sudo systemctl restart sshd
```

This restarts the SSH server service so that the configuration changes take
effect.

### Step 7 — Inspect the saved configuration

```bash
sudo grep PermitRootLogin /etc/ssh/sshd_config
```

This displays matching lines from the SSH server configuration file.

The recorded App Server 1 configuration included:

```text
#PermitRootLogin prohibit-password
# the setting of "PermitRootLogin without-password".
PermitRootLogin no
```

The lines beginning with `#` are comments. The final line is the active
configuration directive.

### Step 8 — Verify service availability

```bash
sudo systemctl is-active sshd
```

Expected result:

```text
active
```

This checks whether the SSH server service is currently active.

A recommended additional verification is to establish a fresh SSH connection
using the normal authorised account before disconnecting the existing
administrative session. This additional connection test was not independently
verified in the supplied record.

### Step 9 — Return to the jump host

```bash
exit
```

Terminates the current SSH session and returns to the originating shell.

Repeat the implementation on the remaining application servers.

## Technical Concepts and Knowledge Gained

### The Linux Root Account

The root account is the primary administrative account on a Linux system.

It normally has broad authority to:

- Modify system configuration files.
- Create and manage users.
- Install and remove software.
- Manage system services.
- Access protected files.
- Configure network settings.

Because of these privileges, access to the root account must be carefully
controlled.

### Direct Root SSH Login

Direct root SSH login allows a user to attempt remote authentication directly as
root.

For example:

```bash
ssh root@stapp01
```

When the configuration contains:

```text
PermitRootLogin yes
```

Direct root SSH authentication is permitted, subject to other authentication and
access control settings.

When the configuration contains:

```text
PermitRootLogin no
```

Direct root SSH login is prohibited, even if the connecting user possesses valid
root authentication credentials.

### Authentication, Authorisation and Privilege Escalation

These are three distinct security concepts.

| Concept | Meaning |
|---|---|
| Authentication | Verifies the identity of a user. |
| Authorisation | Determines what the authenticated user is permitted to do. |
| Privilege escalation | Obtaining elevated permissions through an authorised mechanism such as `sudo`. |

Authentication may involve passwords, SSH keys or other authentication
mechanisms.

Knowing a valid password does not automatically grant administrative
authorisation.

### Individual User Accounts and Sudo

After direct root SSH login is disabled, an authorised administrator can connect
using an individual account:

```bash
ssh tony@stapp01
```

The administrator may subsequently execute privileged commands:

```bash
sudo systemctl restart sshd
```

The user's sudo permissions determine whether the operation is allowed.

When sudo requests authentication, it normally requests the individual user's own
password, although sudo policies can configure different behaviour.

An appropriately authorised user may also obtain a root login shell locally
using:

```bash
sudo -i
```

This is a supplementary example rather than a command required by the
assignment.

Disabling direct root SSH login does not prevent authorised local privilege
escalation.

### SSH Client and Server Configuration

OpenSSH has separate client-side and server-side configuration files.

| Configuration file | Purpose |
|---|---|
| `/etc/ssh/ssh_config` | System-wide SSH client configuration. |
| `/etc/ssh/sshd_config` | SSH server daemon configuration. |

The SSH client configuration controls outgoing SSH connections.

The SSH server configuration controls how the server handles incoming
connections.

Because this assignment concerned incoming root SSH authentication, the
appropriate file was:

```text
/etc/ssh/sshd_config
```

### Configuration Comments and Effective Settings

Lines beginning with `#` are comments and are ignored as configuration
directives.

For example:

```text
#PermitRootLogin yes
```

This does not actively configure the setting.

By contrast:

```text
PermitRootLogin no
```

This is an active configuration directive.

OpenSSH generally uses the first obtained value for a configuration keyword
unless otherwise specified. Included configuration files and conditional `Match`
blocks can affect the effective configuration.

Therefore, inspecting the configuration file alone is not sufficient to
establish every effective setting.

### Configuration Validation

Configuration validation checks whether a configuration file is syntactically
valid before applying it to a running service.

For OpenSSH:

```bash
sudo sshd -t
```

Effective global configuration can be inspected using:

```bash
sudo sshd -T
```

These commands serve different purposes.

| Command | Purpose |
|---|---|
| `sshd -t` | Tests configuration validity. |
| `sshd -T` | Displays effective global configuration. |
| `grep` | Inspects matching text in files or command output. |
| `systemctl is-active` | Checks whether a systemd-managed service is active. |

### Systemd and Service Management

Systemd is a system and service manager used by many Linux distributions.

It manages service startup, shutdown and runtime status.

Common service management commands include:

```bash
sudo systemctl start sshd
sudo systemctl stop sshd
sudo systemctl restart sshd
sudo systemctl status sshd
sudo systemctl is-active sshd
```

These commands are provided as a supplementary reference. Only commands supported
by the implementation record are identified as executed.

### Configuration Backup and Rollback Planning

Before modifying critical configuration files, administrators should preserve a
known-good copy.

This supports recovery if the new configuration is unsuitable.

```mermaid
flowchart TD
    A[Connect to the target server] --> B[Back up the configuration]
    B --> C[Modify the configuration]
    C --> D[Validate syntax and effective settings]
    D --> E[Apply the changes]
    E --> F[Verify service health and connectivity]
```

When modifying SSH settings remotely, maintain an existing administrative session
until a fresh connection has been successfully tested.

### Jump Hosts

A jump host is an intermediary system used to access other servers.

The lab used a jump host to connect to the three application servers.

```mermaid
flowchart LR
    J[Jump Host] --> A1[App Server 1: stapp01]
    J --> A2[App Server 2: stapp02]
    J --> A3[App Server 3: stapp03]
```

Jump hosts can provide a controlled point of administrative access to
infrastructure.

### Linux Server Hardening

Server hardening involves reducing security risks by restricting unnecessary
access and configuring systems according to appropriate security requirements.

Disabling direct root SSH login supports:

- Reduced direct privileged authentication exposure.
- Individual user accountability.
- Controlled privilege escalation.
- Improved administrative access management.
- Auditing when appropriate logging is configured.

## Verification

Recorded verification command set:

```bash
sudo grep PermitRootLogin /etc/ssh/sshd_config
sudo sshd -t
sudo sshd -T | grep permitrootlogin
sudo systemctl is-active sshd
```

Expected verification results:

| Verification | Expected result |
|---|---|
| Configuration directive | `PermitRootLogin no` |
| Syntax validation | No errors |
| Effective global setting | `permitrootlogin no` |
| SSH service status | `active` |

### Implementation Status

| Server | Available evidence |
|---|---|
| `stapp01` | Active `PermitRootLogin no` directive and successful service restart supported by screenshots. |
| `stapp02` | Implementation completion reported by the learner. |
| `stapp03` | Implementation completion reported by the learner. |

Terminal outputs for the remaining servers are not fabricated.

**Verification status:** Implementation reported complete across all three
application servers. App Server 1 configuration supported by screenshots.
Complete independent verification outputs for all three servers and the official
KodeKloud assessment result are not available in the supplied record.

## Key Takeaways

- Direct root SSH login can be disabled without disabling the root account.
- Authentication and authorisation are different security concepts.
- Administrators should use individual accounts and controlled privilege
  escalation.
- SSH client and server configuration files serve different purposes.
- Configuration files should be backed up before modification.
- Validate configuration syntax before restarting critical services.
- Inspect effective settings instead of relying solely on configuration file
  contents.
- Verify both service health and remote connectivity after infrastructure
  changes.

## Skills Acquired

- Linux server hardening.
- OpenSSH configuration management.
- Privileged access management.
- SSH administration.
- Linux configuration backups.
- Systemd service administration.
- Vi and Vim configuration editing.
- Configuration validation.
- Multi-server infrastructure administration.

## Potential CV Achievement

Implemented SSH security hardening across three Linux application servers by
restricting direct root access, managing configuration backups and applying
configuration validation practices.
