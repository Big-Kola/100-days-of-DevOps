# Day 02 — Temporary Linux User with Account Expiration

- **Date:** 25 November 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** 100 Days of DevOps

## Business Scenario

The Nautilus project required a developer named John to have temporary access to
one of its application servers.

The developer's access needed to remain valid only for a specified period.

Rather than relying on an administrator to remember to disable the account
manually, the system administration team required an account expiration policy.

This helps manage temporary access and reduces the risk of accounts remaining
active after their intended usage period.

## Task Requirements

- Create a user named `john`.
- Use a lowercase username.
- Create the account on App Server 3 (`stapp03`).
- Configure the account expiration date as 15 April 2027.

## Task Interpretation

The organisation requires time-bound access for a developer.

The appropriate solution is to configure a Linux account with an expiration date
during creation.

After the specified expiration date, the account should no longer permit ordinary
authentication through services that enforce the account expiration policy.

This provides automated account lifecycle management without requiring an
administrator to manually disable the account on the specified date.

## Implementation

### Step 1 — Connect to App Server 3

```bash
ssh banner@stapp03
```

Establishes a secure remote connection to the required application server.

### Step 2 — Create the temporary account

```bash
sudo useradd -e 2027-04-15 john
```

| Component | Purpose |
|---|---|
| `sudo` | Executes the operation with administrative privileges. |
| `useradd` | Creates a new Linux user account. |
| `-e` | Defines the account expiration date. |
| `2027-04-15` | Specifies the expiry date in YYYY-MM-DD format. |
| `john` | Specifies the username. |

### Step 3 — Verify the expiration configuration

```bash
sudo chage -l john
```

The `chage` command is used to inspect and manage password ageing and account
expiration information.

The `-l` option lists the account's configured ageing information.

The actual verification output confirmed:

```text
Account expires : Apr 15, 2027
```

## Technical Concepts and Knowledge Gained

### Temporary User Accounts

Temporary accounts are useful when individuals require access for a limited
period.

Examples include:

- Contractors.
- External consultants.
- Temporary developers.
- Interns.
- Project-based personnel.

Configuring an expiration date helps prevent unnecessary access after the agreed
period.

### Account Lifecycle Management

Account lifecycle management involves managing a user's access from account
creation through modification, expiration and eventual removal.

Typical stages include:

1. Account creation.
2. Permission assignment.
3. Active usage.
4. Access review.
5. Account expiration or deactivation.
6. Account removal where appropriate.

### Account Expiration vs Password Expiration

These are different security controls.

| Account expiration | Password expiration |
|---|---|
| Restricts access to the user account after a specified date. | Controls how long a password remains valid. |
| Useful for temporary employment or project access. | Useful for password ageing policies. |
| Does not automatically delete the account. | Does not necessarily disable the entire account. |
| Can be configured with `useradd -e`. | Can be managed using password ageing settings. |

An expired account may still exist in the system's account database, and its
associated files may remain on the server.

### Linux Account Information Files

Linux commonly uses several files for local account information.

| File | Purpose |
|---|---|
| `/etc/passwd` | Stores basic local user account information. |
| `/etc/shadow` | Stores password hashes and account ageing information. |
| `/etc/group` | Stores local group information. |

The `/etc/shadow` file is normally restricted because it contains sensitive
authentication information.

Administrative commands such as `chage` provide a controlled way to inspect and
manage account ageing information.

### Time-Bound Access Management

Time-bound access reduces the security risks associated with long-lived or
forgotten user accounts.

It is particularly relevant to cloud infrastructure, enterprise environments and
temporary project access.

A relatable example is an employee access card configured to stop working after
the employee's contract ends.

### Additional Commands — Reference Only

For an existing account, an administrator can configure the account expiration
date using:

```bash
sudo chage -E 2027-04-15 john
```

Alternatively:

```bash
sudo usermod -e 2027-04-15 john
```

These are supplementary examples for revision and were not executed during this
assignment.

## Verification

Actual verification command:

```bash
sudo chage -l john
```

Confirmed result:

```text
Account expires : Apr 15, 2027
```

| Requirement | Verification |
|---|---|
| Username | `john` |
| Target server | `stapp03` |
| Account expiration | 15 April 2027 |
| Expiration configuration | Confirmed through terminal output |

**Verification status:** Implementation and account expiration verified through
terminal output. Official KodeKloud assessment result not available in the
supplied record.

## Key Takeaways

- Linux supports automated account expiration.
- Temporary access should have a defined validity period.
- Account expiration and password expiration are different controls.
- Account expiration does not automatically delete the account.
- Security configurations should be verified after implementation.
- Administrative changes should remain within the actual task requirements.

## Skills Acquired

- Linux user provisioning.
- Temporary account management.
- Account lifecycle management.
- Account expiration policies.
- SSH administration.
- Identity and access management.
- Configuration verification.

## Potential CV Achievement

Implemented time-bound Linux user access by provisioning temporary accounts with
automated expiration policies and verifying account lifecycle configurations.
