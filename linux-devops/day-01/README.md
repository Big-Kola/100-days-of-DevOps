# Day 01 — Linux User Setup with a Non-Interactive Shell

- **Date:** 24 November 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** 100 Days of DevOps

## Business Scenario

The system administration team at xFusionCorp Industries required a Linux user
account to accommodate the specifications of a backup agent tool.

The account needed to support automated operations without providing unnecessary
interactive shell access.

This configuration helps restrict access to system resources and reduces the
security risks associated with service accounts.

## Task Requirements

- Create a user named `mariyam`.
- Create the user on App Server 3 (`stapp03`) within the Stratos Datacenter.
- Configure the account with a non-interactive shell.

## Task Interpretation

The organisation requires a dedicated Linux account for an automated backup
service.

Unlike a regular human user, the backup service does not require access to an
interactive command-line shell.

The appropriate solution is to create the account and assign a non-interactive
login shell, such as `/sbin/nologin`, which prevents ordinary interactive shell
access.

This supports the principle of least privilege by restricting the account to its
intended purpose.

## Implementation

> The exact Day 1 terminal history was not fully retained. The steps below
> document the implementation approach used. They should not be read as a
> verbatim record in which every command was independently captured.

### Step 1 — Connect to App Server 3

```bash
ssh banner@stapp03
```

This establishes a secure remote connection to App Server 3 using the authorised
user account `banner`.

### Step 2 — Confirm the server and login identity

```bash
hostname
whoami
```

- `hostname` displays the name of the current server.
- `whoami` displays the currently logged-in username.

These commands help ensure that administrative operations are performed on the
intended server.

### Step 3 — Identify the non-interactive shell

```bash
which nologin
```

The command attempts to locate the `nologin` executable within the system's
executable search path.

A common location is:

```text
/sbin/nologin
```

The actual location may vary depending on the Linux distribution.

### Step 4 — Create the Linux user

```bash
sudo useradd -s /sbin/nologin mariyam
```

| Component | Purpose |
|---|---|
| `sudo` | Executes the command with elevated privileges. |
| `useradd` | Creates a new Linux user account. |
| `-s` | Specifies the user's login shell. |
| `/sbin/nologin` | Prevents ordinary interactive shell access. |
| `mariyam` | Specifies the username to create. |

## Technical Concepts and Knowledge Gained

### Linux User Accounts

A Linux user account provides an identity through which a person, application or
service can access system resources.

Each account generally has:

- Username.
- User ID (UID).
- Primary group ID (GID).
- Home directory setting.
- Login shell.

Linux uses user identities and permissions to determine which resources an
account can access.

### Human Users and Service Accounts

| Human user account | Service account |
|---|---|
| Associated with an individual. | Associated with an application or automated service. |
| May require interactive terminal access. | Often does not require interactive terminal access. |
| Used to perform administrative or operational tasks. | Used to run processes or automated workloads. |

Service accounts should receive only the permissions required for their intended
functions.

### What Is a Shell?

A shell is a program that provides an interface between a user and the operating
system.

It accepts commands, interprets them and requests the operating system to perform
the corresponding operations.

Examples include:

- Bash: `/bin/bash`
- Zsh: `/bin/zsh`
- Bourne-compatible shell: `/bin/sh`

### Interactive and Non-Interactive Login Shells

An interactive shell allows a user to enter commands and receive responses.

For example, `/bin/bash` can provide a normal terminal session.

The `/sbin/nologin` program, when configured as a user's login shell, prevents
the account from obtaining a normal interactive login shell.

This is useful for accounts associated with automated services that do not
require human interaction.

Configuring a non-interactive login shell does not necessarily prevent a service
from running processes under that user identity.

### SSH

SSH stands for Secure Shell.

It provides encrypted communication between computers and allows administrators
to remotely manage Linux servers.

The general connection syntax is:

```bash
ssh username@hostname
```

The username identifies the account used for authentication, while the hostname
identifies the remote server.

### Principle of Least Privilege

The principle of least privilege requires granting users and applications only
the access necessary to perform their intended functions.

Assigning a non-interactive shell to a service account helps prevent unnecessary
interactive access.

## Verification

The following commands are appropriate for verifying the implementation:

```bash
id mariyam
```

This displays the account's UID, GID and group memberships.

```bash
getent passwd mariyam
```

This retrieves the user's account record through the system's configured account
databases.

An illustrative account record would be:

```text
mariyam:x:1002:1002::/home/mariyam:/sbin/nologin
```

The UID, GID and home directory in this example are illustrative and are not
confirmed lab values.

The important verification is that the account exists and its login shell is
configured as `/sbin/nologin` or the appropriate equivalent on the server.

**Verification status:** Implementation approach documented. Exact historical
terminal output and official KodeKloud assessment result are not available in the
supplied record.

## Key Takeaways

- Linux accounts can be configured for specific operational purposes.
- Not every account requires an interactive login shell.
- Service accounts should receive only the privileges necessary for their
  intended functions.
- The `useradd` command supports configuring the login shell during account
  creation.
- User account configurations should be verified after creation.

## Skills Acquired

- Linux user administration.
- Remote server access using SSH.
- Service account configuration.
- Login shell management.
- Identity and access management.
- Principle of least privilege.

## Potential CV Achievement

Configured Linux service accounts with non-interactive login shells to support
automated operations and restrict unnecessary interactive access.
