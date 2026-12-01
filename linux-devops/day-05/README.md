# Day 05 — SELinux Installation and Configuration

- **Date:** 28 November 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** 100 Days of DevOps
- **Day:** 05

## Business Scenario

Following a security audit, the xFusionCorp Industries security team decided to
introduce Security-Enhanced Linux (SELinux) to improve application and server
security within the Stratos Datacenter.

The team requires the necessary SELinux packages to be installed on App Server 2.

However, SELinux must remain disabled until the required application configuration
changes have been completed. A maintenance reboot has already been scheduled, so no
immediate server reboot is required.

## Task Requirements

- Connect to App Server 2.
- Install the required SELinux packages.
- Configure SELinux to remain disabled after reboot.
- Do not reboot the server.
- Disregard the current runtime SELinux status.

## Environment

| Property | Value |
|---|---|
| Datacenter | Stratos Datacenter |
| Target server | `stapp02` |
| Server role | Application Server 2 |
| User | `steve` |
| Operating system | CentOS Stream 9 |
| Distribution family | RHEL |
| Package manager | DNF |
| Initial runtime SELinux status | Disabled |
| Original persistent configuration | Enforcing |
| Final persistent configuration | Disabled |
| SELinux policy type | Targeted |

## Task Interpretation

The ticket has two distinct outcomes:

1. The SELinux software and management utilities must be present on the server.
2. The persistent configuration must request the disabled state after the next
   reboot.

The task does not require enabling SELinux enforcement. It also does not require
changing every SELinux-related kernel setting, modifying the bootloader, or
rebooting the server.

The key subtlety is that the current runtime status and the persistent
configuration can disagree. At the start of the assignment the runtime status was
disabled, while `/etc/selinux/config` still specified enforcing. Inspecting only
`sestatus` would have given a misleading picture of what would happen after the
already scheduled reboot.

The implementation therefore focused on the persistent configuration file, package
verification and safe change management. The runtime state was deliberately left
alone because the maintenance window will handle the reboot.

## Implementation

### Step 1 — Connect to the Application Server

```bash
ssh steve@stapp02
```

SSH, or Secure Shell, provides an encrypted remote administration session. The
client authenticates to the remote host and opens a shell over the network.

| Component | Purpose |
|---|---|
| `ssh` | Secure Shell client. |
| `steve` | Remote user account. |
| `stapp02` | Target application server hostname. |

Before making infrastructure changes it is important to confirm that the correct
server has been accessed. Applying a security configuration to the wrong host can
cause an outage or create an inconsistent security baseline.

Login credentials and SSH host fingerprints are intentionally excluded from this
public documentation.

### Step 2 — Identify the Operating System

```bash
cat /etc/os-release
```

Relevant verified output:

```text
NAME="CentOS Stream"
VERSION="9"
ID="centos"
ID_LIKE="rhel fedora"
VERSION_ID="9"
PRETTY_NAME="CentOS Stream 9"
```

The `cat` command prints the contents of a file. `/etc/os-release` is a
standardised file that describes the operating system distribution.

Identifying the distribution and version before installation is necessary because
different Linux distributions use different package managers, package names and
configuration methods. The `ID_LIKE="rhel fedora"` line confirms a
Red Hat Enterprise Linux-compatible family, which in turn indicates that DNF and
RPM are the appropriate package tools.

| Field | Meaning |
|---|---|
| `NAME` | Human-readable distribution name. |
| `VERSION` | Distribution version. |
| `ID` | Machine-readable distribution identifier. |
| `ID_LIKE` | Related distribution families. |
| `VERSION_ID` | Machine-readable version. |
| `PRETTY_NAME` | Display name including version. |

### Step 3 — Inspect the SELinux Runtime Status

```bash
sestatus
```

Actual output:

```text
SELinux status: disabled
```

`sestatus` reports the current SELinux state and related policy information. The
runtime status describes what the kernel is doing now; it does not necessarily
describe what will happen during the next boot.

The lab explicitly instructed that the current runtime status should be
disregarded. It was recorded for context, not used as the basis for the change.

### Step 4 — Inspect Available Repositories

The reference command used in the installation workflow was:

```bash
sudo dnf repolist enabled
```

Repositories are configured sources of software packages and package metadata.
DNF consults the enabled repositories when resolving an installation request.

| Component | Purpose |
|---|---|
| `sudo` | Executes the command with administrative privileges. |
| `dnf` | Package manager. |
| `repolist` | Lists repository information. |
| `enabled` | Restricts the result to enabled repositories. |

This command establishes which package sources are available. Repository output is
environment-specific and is not reproduced here.

### Step 5 — Query Existing SELinux Packages

```bash
rpm -q selinux-policy selinux-policy-targeted policycoreutils libselinux-utils policycoreutils-python-utils setools-console
```

`rpm` queries the local RPM package database. The `-q` option selects query mode,
and each following argument is a package name.

This step establishes which packages are already recorded as installed before any
installation command is run. It distinguishes existing software from newly
installed software.

| Component | Purpose |
|---|---|
| `rpm` | RPM package management utility. |
| `-q` | Query installed packages. |
| Package names | The six SELinux packages relevant to the task. |

### Step 6 — Install Core SELinux Packages

The installation workflow used the following core package command:

```bash
sudo dnf install -y selinux-policy selinux-policy-targeted policycoreutils libselinux-utils
```

DNF installs the requested packages and resolves any required dependencies. If a
requested package is already installed, DNF recognises its existing installation
rather than reinstalling it unnecessarily.

| Component | Purpose |
|---|---|
| `sudo` | Executes with administrative privileges. |
| `dnf` | Package manager. |
| `install` | Requests package installation. |
| `-y` | Answers the confirmation prompt automatically. |
| Package names | Core policy and utility packages. |

### Step 7 — Install Additional Management Tools

```bash
sudo dnf install -y policycoreutils-python-utils setools-console
```

The successful installation of `setools-console` was explicitly visible in the
terminal output.

The two commands together request six packages. Because some packages may already
have existed on the server, this documentation does not claim that all six were
newly installed. The verified end state is that all six are present.

| Package | Purpose |
|---|---|
| `policycoreutils-python-utils` | Provides additional management utilities, including `semanage`. |
| `setools-console` | Provides security policy analysis utilities. |

### Step 8 — Verify Package Installation

```bash
rpm -q selinux-policy selinux-policy-targeted policycoreutils libselinux-utils policycoreutils-python-utils setools-console
```

Actual verified output:

```text
selinux-policy-38.1.87-1.el9.noarch
selinux-policy-targeted-38.1.87-1.el9.noarch
policycoreutils-3.6-9.el9.x86_64
libselinux-utils-3.6-5.el9.x86_64
policycoreutils-python-utils-3.6-9.el9.noarch
setools-console-4.4.4-1.el9.x86_64
```

An RPM package identifier has the following general form:

```text
name-version-release.architecture
```

Taking `policycoreutils-3.6-9.el9.x86_64` as an example:

| Component | Value | Meaning |
|---|---|---|
| Name | `policycoreutils` | Package name. |
| Version | `3.6` | Upstream version. |
| Release | `9.el9` | Package release and target distribution. |
| Architecture | `x86_64` | 64-bit x86 binary package. |

`noarch` indicates architecture-independent content, such as documentation,
scripts or configuration data that is not compiled for a specific processor.

### Step 9 — Verify Management Utilities

```bash
which semanage restorecon setsebool
```

Actual output:

```text
/usr/sbin/semanage
/usr/sbin/restorecon
/usr/sbin/setsebool
```

`which` locates executable commands through the directories listed in the
configured `PATH`.

The presence of these commands confirms that the relevant management utilities are
available. It does not independently establish that SELinux enforcement is active.
Tool availability and policy enforcement are separate concerns.

### Step 10 — Inspect Persistent SELinux Configuration

```bash
cat /etc/selinux/config
```

Relevant original settings:

```ini
SELINUX=enforcing
SELINUXTYPE=targeted
```

The runtime status was disabled, but the persistent configuration specified
enforcing mode. This is exactly the kind of discrepancy that makes runtime-only
inspection insufficient.

| Setting | Original value | Meaning |
|---|---|---|
| `SELINUX` | `enforcing` | SELinux policy would be enforced after the next boot. |
| `SELINUXTYPE` | `targeted` | The targeted policy would be used. |

### Step 11 — Back Up the Configuration

```bash
sudo cp /etc/selinux/config /etc/selinux/config.bak
```

Verify the backup:

```bash
ls -l /etc/selinux/config*
```

Both the original configuration file and the backup were confirmed to exist.

A configuration backup preserves a known-good copy before a change. It supports
rollback planning and provides evidence of the original state. In a production
change process, the backup location, retention period and restoration procedure
should be agreed in advance.

| Component | Purpose |
|---|---|
| `cp` | Copies a file. |
| `/etc/selinux/config` | Source configuration file. |
| `/etc/selinux/config.bak` | Destination backup file. |
| `ls -l` | Lists file metadata, including permissions and ownership. |
| `*` | Shell wildcard matching the configuration and backup. |

### Step 12 — Modify the Persistent Configuration

```bash
sudo vi /etc/selinux/config
```

The following setting was changed:

```ini
SELINUX=enforcing
```

To:

```ini
SELINUX=disabled
```

The existing policy type was left unchanged:

```ini
SELINUXTYPE=targeted
```

The change was saved. The policy type was preserved because the ticket only
required the disabled state; changing unrelated settings would have exceeded the
approved scope.

### Step 13 — Verify the Persistent Configuration

```bash
grep '^SELINUX=' /etc/selinux/config
```

Actual output:

```text
SELINUX=disabled
```

`grep` searches text and prints matching lines. The pattern `^SELINUX=` uses the
beginning-of-line anchor `^`, so only a line that starts with `SELINUX=` matches.

This matters because the configuration file may contain commented example lines
such as `# SELINUX=enforcing`. Without the anchor, those comments could also match
and make the verification ambiguous.

| Component | Meaning |
|---|---|
| `grep` | Text search utility. |
| `'^SELINUX='` | Match a line beginning with `SELINUX=`. |
| `^` | Beginning-of-line regular expression anchor. |
| `/etc/selinux/config` | File being searched. |

### Step 14 — Respect the Scheduled Maintenance Window

No reboot was performed during the documented assignment. The security
configuration was prepared for the scheduled maintenance reboot.

The post-reboot state was not independently tested. The verified result is the
persistent configuration in `/etc/selinux/config`, not the state of the running
kernel after a future restart.

## Technical Knowledge Acquired

### 1. Security-Enhanced Linux

SELinux stands for Security-Enhanced Linux.

It is a Linux kernel security mechanism that implements Mandatory Access Control
through centrally defined security policies. It provides additional restrictions on
applications, processes and access to operating system resources, and it
complements traditional Linux file permissions.

Traditional permissions answer questions such as "who owns this file and what may
the owner do?" SELinux answers a different question: "is this process type allowed
to access this resource type under the loaded policy?"

### 2. Discretionary Access Control vs Mandatory Access Control

| Feature | DAC | MAC |
|---|---|---|
| Full meaning | Discretionary Access Control | Mandatory Access Control |
| Linux implementation | Traditional file permissions | SELinux security policies |
| Access decisions | User identity, ownership and permissions | Security contexts and policy rules |
| Common administration tools | `chmod`, `chown`, `chgrp` | `semanage`, `restorecon` and related utilities |
| Can ordinary file permissions override it? | File owners can generally modify DAC permissions | Changing DAC permissions does not override SELinux policy |

Day 04 studied traditional file permissions and `chmod`. That work was DAC:
permissions were attached to files and controlled by ownership. SELinux adds a
separate, policy-driven layer that the file owner cannot simply switch off by
changing permission bits.

### 3. Practical Application Security Example

Imagine that a Linux user called Tony owns three files:

| File | Owner | Permissions |
|---|---|---|
| `website.html` | Tony | 600 |
| `salary.csv` | Tony | 600 |
| `passwords.txt` | Tony | 600 |

An application running under Tony's identity could potentially access all three
files through ordinary Linux permissions.

However, the application only needs `website.html`.

An appropriate SELinux policy can confine the application so that it can access
web content but cannot access salary and password information. Tony may still
access his own files through an authorised shell.

This demonstrates that SELinux restricts process behaviour independently of
ordinary user permissions. It is an illustrative policy example, not a
configuration implemented during the assignment.

### 4. SELinux and Traditional Permissions

Both security mechanisms must permit an operation when SELinux is enforcing.

| DAC decision | SELinux decision | Final result |
|---|---|---|
| Allow | Allow | Access granted |
| Allow | Deny | Access denied |
| Deny | Allow | Access denied |
| Deny | Deny | Access denied |

Even changing a file to `777` does not automatically override a restrictive SELinux
policy. This layered behaviour is an example of defence in depth: an attacker must
defeat more than one independent control to reach protected data.

### 5. SELinux Operating Modes

| Mode | Behaviour |
|---|---|
| Enforcing | Security policies are loaded and violations are blocked and logged. |
| Permissive | Security policies remain loaded, but violations are generally permitted and logged. |
| Disabled | No SELinux policy is loaded or enforced. |

Permissive mode is commonly preferred when investigating application compatibility
problems in production because it records what the policy would have blocked
without interrupting the application. The logs can then be reviewed and the policy
corrected before enforcement is enabled.

Today's lab explicitly required the disabled configuration. That is a different
objective from troubleshooting under permissive mode.

### 6. Why Install SELinux Before Enforcing Policies?

Existing applications may use custom directories, non-standard ports, shared
storage or other configurations that conflict with SELinux policies. Immediately
enforcing policies without testing could interrupt legitimate application
operations.

An illustrative rollout strategy is:

1. Install required packages.
2. Review existing application configurations.
3. Prepare appropriate SELinux policies and labels.
4. Test application behaviour in permissive mode.
5. Enable enforcing mode.
6. Monitor security events and application functionality.

This is a recommended rollout strategy, not the specific lab requirement. The lab
required the disabled state so that application configuration work could be
completed before SELinux was introduced after the maintenance reboot.

### 7. SELinux Security Contexts

SELinux uses security labels associated with processes and resources.

Example:

```text
system_u:object_r:httpd_sys_content_t:s0
```

Each component has a meaning:

| Component | Value in example | Meaning |
|---|---|---|
| SELinux user | `system_u` | SELinux identity associated with the subject or object. |
| Role | `object_r` | Role used for file objects. |
| Type | `httpd_sys_content_t` | Type used by type enforcement. |
| Security level | `s0` | MLS or MCS security level. |

Type enforcement is central to targeted SELinux policy. Processes run in a domain,
such as `httpd_t`, and resources have a type, such as `httpd_sys_content_t`. Policy
rules decide whether the domain may access the type.

Illustrative types:

| Type | Meaning |
|---|---|
| `httpd_t` | Apache process domain |
| `httpd_sys_content_t` | Web server content |
| `user_home_t` | User home directory content |
| `shadow_t` | Shadow password information |
| `mysqld_db_t` | MySQL database content |

The following reference commands display context information. They were not
executed during this assignment:

```bash
ls -Z
```

```bash
ls -lZ
```

```bash
ps -eZ
```

| Command | Purpose |
|---|---|
| `ls -Z` | Lists files with their SELinux security contexts. |
| `ls -lZ` | Combines long listing details with security contexts. |
| `ps -eZ` | Lists processes with their SELinux domains and contexts. |

### 8. SELinux Package Responsibilities

| Package | Purpose |
|---|---|
| `selinux-policy` | Foundational SELinux policy infrastructure |
| `selinux-policy-targeted` | Targeted application security policies |
| `policycoreutils` | Core SELinux management utilities |
| `libselinux-utils` | SELinux status and mode utilities |
| `policycoreutils-python-utils` | Additional management utilities, including `semanage` |
| `setools-console` | Security policy analysis utilities |

The SELinux enforcement mechanism is integrated into the kernel. Installing
management packages does not independently guarantee active enforcement. Package
installation, policy loading and kernel configuration are related but distinct.

### 9. SELinux Management Commands

| Command | Purpose |
|---|---|
| `sestatus` | Displays SELinux status and related configuration information |
| `getenforce` | Displays the current SELinux mode |
| `setenforce` | Changes an active SELinux system between enforcing and permissive modes |
| `semanage` | Manages policy settings, contexts and port mappings |
| `restorecon` | Restores expected SELinux security contexts |
| `setsebool` | Changes SELinux policy boolean settings |
| `ls -Z` | Displays file security contexts |

Commands executed during the assignment were `sestatus`, the `rpm` and `dnf`
package operations, `which`, `cat`, `cp`, `ls`, `vi` and `grep`. The remaining
commands in the table are supplementary reference knowledge.

`setenforce` cannot change a system from disabled mode to enforcing mode without a
policy being loaded. It operates on an active SELinux system.

### 10. Linux Package Management

RPM and DNF serve different but complementary roles.

| Feature | RPM | DNF |
|---|---|---|
| Query installed packages | Yes | Yes |
| Install packages | Yes | Yes |
| Automatically retrieve dependencies | No | Yes |
| Work with configured repositories | No | Yes |
| Typical usage | Package inspection and low-level management | Repository-based package management |

RPM is the low-level package format and database utility. DNF is the higher-level
package manager that works with repositories, resolves dependencies and invokes the
RPM layer to complete transactions.

Arguments used during the assignment:

| Argument | Meaning |
|---|---|
| `rpm -q` | Query installed packages. |
| `dnf install` | Install specified software. |
| `-y` | Automatically approve confirmation prompts. |
| `dnf repolist enabled` | List enabled repositories. |
| `sudo` | Execute with elevated privileges. |

A complete operating system upgrade was unnecessary because the requirement was
limited to installing SELinux packages and changing one persistent setting.
Upgrading every installed package would have introduced avoidable risk, consumed
maintenance time and exceeded the approved scope.

### 11. DNF Installation Transaction

A DNF installation proceeds through several stages:

| Stage | Purpose |
|---|---|
| Downloading packages | Retrieves package files and metadata from repositories. |
| Transaction check | Confirms that the requested changes are consistent. |
| Transaction test | Tests whether the transaction can complete safely. |
| Package installation | Unpacks and installs the package content. |
| Running installation scriptlets | Executes package-provided maintainer scripts where required. |
| Verification | Checks package integrity and installation results. |
| Transaction completion | Records the completed transaction in the package database. |

These stages explain why installation output can be longer than a simple download
message. The package manager is validating and recording the change, not merely
copying files.

### 12. Runtime vs Persistent Configuration

Runtime configuration describes the currently active system behaviour. Persistent
configuration describes the settings intended to apply during subsequent startup or
reboot.

In this assignment:

| Configuration | Initial value |
|---|---|
| Runtime SELinux status | Disabled |
| Persistent SELinux configuration | Enforcing |

The persistent configuration was changed to disabled.

Inspecting runtime status alone would have been insufficient because it would have
suggested that the server was already configured as required. The scheduled reboot
would then have loaded enforcing mode unexpectedly. Checking the configuration file
revealed the true intended post-reboot behaviour.

### 13. CentOS Stream 9 and Full Kernel-Level Disabling

On RHEL 9-based systems, setting:

```ini
SELINUX=disabled
```

prevents SELinux policy loading during startup but does not necessarily remove all
SELinux kernel hooks. For complete kernel-level disabling, modern RHEL
documentation recommends configuring the kernel boot parameter:

```text
selinux=0
```

A supplementary reference command is:

```bash
sudo grubby --update-kernel ALL --args selinux=0
```

This command was not executed during the assignment. The bootloader was not
modified, and full kernel-level disabling was not verified.

The implemented lab configuration was `SELINUX=disabled` in `/etc/selinux/config`.
This is documented accurately as the persistent configuration change, not as proof
that every SELinux kernel hook has been removed.

### 14. Production Change Management

| Practice | Purpose |
|---|---|
| Maintenance windows | Schedule disruptive work when operational impact is controlled. |
| Configuration backups | Preserve a known-good state for rollback. |
| Rollback planning | Define how to restore service if the change fails. |
| Limiting changes to approved requirements | Reduce unintended side effects. |
| Avoiding unnecessary operating system upgrades | Lower risk and preserve compatibility. |
| Avoiding unauthorised server reboots | Protect availability and user trust. |
| Preserving application availability | Ensure the change does not interrupt business services. |

This assignment deliberately avoided a reboot because a maintenance window was
already scheduled. It also avoided unrelated package upgrades and preserved the
existing policy type. Those decisions reflect controlled change management rather
than a lack of technical capability.

## Verification Summary

| Requirement | Result |
|---|---|
| Correct server accessed | Confirmed |
| Operating system identified | CentOS Stream 9 |
| Core SELinux packages present | Confirmed |
| Additional management utilities present | Confirmed |
| Configuration backup created | Confirmed |
| Persistent disabled setting | Confirmed |
| Kernel bootloader modified | No |
| Post-reboot state tested | No |
| Official KodeKloud assessment | Not independently confirmed |

## Key Takeaways

- Runtime state and persistent configuration answer different questions and can
  disagree.
- The SELinux packages can be installed while enforcement remains disabled.
- A configuration backup provides a rollback path before editing a security file.
- The `^` anchor in `grep '^SELINUX='` excludes commented example lines.
- `SELINUX=disabled` in `/etc/selinux/config` is not the same as full kernel-level
  disabling with `selinux=0`.
- Installing management utilities does not prove that SELinux is enforcing.
- A scheduled maintenance window should be respected rather than triggering an
  unapproved reboot.
- Controlled changes avoid unrelated upgrades and preserve settings outside the
  approved scope.

## Skills Acquired

- Linux administration.
- SELinux fundamentals.
- Mandatory Access Control.
- Discretionary Access Control.
- Linux package management.
- RPM package verification.
- DNF software installation.
- Security configuration management.
- Configuration backups.
- Runtime and persistent configuration management.
- Controlled infrastructure changes.
- Defence in depth.

## Potential CV Achievement

Installed and verified SELinux security packages on CentOS Stream 9, managing
persistent security configurations, configuration backups and controlled
infrastructure changes in accordance with scheduled maintenance requirements.

## Related References

- [Linux Command Reference](../../resources/linux-command-reference.md)
- [Linux Administration Fundamentals](../../resources/linux-administration-fundamentals.md)
- [Linux and System Administration Track](../README.md)
- [Main Portfolio README](../../README.md)
