# Day 10 — Automated Website Backup and Remote Storage

- **Date:** 4 December 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** 100 Days of DevOps
- **Day:** 10
- **Status:** Verified by local and remote archive inspection and matching SHA-256 checksums; the official assessment result was not independently captured.

## Business Scenario

The Nautilus application team hosts static website content under
`/var/www/html/official` on Nautilus App Server 3. The content is operationally
important, and a copy that exists only on the web server is exposed to accidental
deletion, filesystem corruption, failed upgrades and loss of the server itself.

The team wanted a repeatable backup process rather than a manual copy performed
after an incident. The backup had to archive the website directory, retain a local
copy on the application server and transfer a second copy to the dedicated
Nautilus Storage Server. The transfer had to run without interactive passwords so
that it could later be scheduled.

## Task Objective

Create an automated, non-interactive Bash backup script on App Server 3 that
archives `/var/www/html/official` as `/archives/xfusioncorp_official.zip` and
transfers the archive to `/archives` on the Nautilus Storage Server using
passwordless SSH, without requiring `sudo`.

## Task Requirements

| Requirement | Value |
|---|---|
| Source server | `stapp03` (Nautilus App Server 3) |
| Source user | `banner` |
| Source directory | `/var/www/html/official` |
| Local archive path | `/archives/xfusioncorp_official.zip` |
| Local archive directory | `/archives` |
| Destination server | `ststor01` (Nautilus Storage Server) |
| Destination user | `natasha` |
| Remote archive directory | `/archives` |
| Authentication | Passwordless SSH public-key authentication |
| Privilege requirement | Execute without `sudo` |
| Script path | `/scripts/official_archive.sh` |
| Archive format | ZIP |

The assignment required the script itself to perform the backup. Creating the SSH
trust relationship, installing the ZIP utility and confirming directory
permissions were prerequisites, not actions that the backup script had to repeat
on every execution.

## Implementation Environment

| Property | Observed value |
|---|---|
| Operating system family | RHEL 9-based Linux |
| ZIP package | `zip-3.0-35.el9.x86_64` |
| SSH key type | ED25519 |
| Key files | `/home/banner/.ssh/id_ed25519` and `id_ed25519.pub` |
| Script interpreter | Bash (`/bin/bash`) |
| Remote transfer utility | `scp` over SSH |
| Verification utility | `sha256sum` |

The earlier attempt on App Server 2 was interrupted by an unresponsive lab
terminal. The lab environment was restarted and the replacement assignment
targeted App Server 3. This document records only the completed App Server 3
implementation; the interrupted attempt is not presented as a separate completed
task.

## Task Interpretation

The task combined three distinct responsibilities:

1. **Prerequisite configuration** — confirm that the archive utility exists, that
   the source and destination directories are accessible, and that the source
   account can authenticate to the destination account without a password.
2. **Backup automation** — create a ZIP archive of the website directory in the
   local archive directory.
3. **Secure remote storage** — copy the completed archive to the Storage Server
   and verify that both copies are identical.

The script was deliberately kept small. It does not install packages, create
directories, modify permissions or use `sudo`. Those are environment preparation
steps. A backup script that changes system state on every run is harder to audit
and more likely to fail for reasons unrelated to the backup itself.

The implementation also separates *creating* an archive from *proving* that the
archive arrived intact. A successful `scp` exit status is useful evidence, but a
checksum comparison is stronger evidence that the bytes on the destination match
the bytes on the source.

## Architecture

```mermaid
flowchart TD
    A["Website directory<br/>/var/www/html/official"] --> B["Bash backup script<br/>/scripts/official_archive.sh"]
    B --> C["ZIP archive on App Server 3<br/>/archives/xfusioncorp_official.zip"]
    C --> D["Passwordless SCP over SSH<br/>banner@stapp03 to natasha@ststor01"]
    D --> E["Storage Server archive directory<br/>/archives/"]
    E --> F["SHA-256 integrity verification<br/>local and remote checksums"]
```

The diagram shows the data path only. Successful execution also depends on the SSH
trust relationship, write permission on both archive directories and a working
ZIP utility.

## Implementation

### Step 1 — Connect to App Server 3

```bash
ssh banner@stapp03
```

The connection was made as the `banner` account because the script must run
without `sudo` under that account. Working as the intended execution identity
exposed the same permissions and SSH configuration that the scheduled job would
use.

### Step 2 — Verify ZIP Installation

```bash
rpm -q zip
```

Result:

```text
zip-3.0-35.el9.x86_64
```

| Component | Purpose |
|---|---|
| `rpm` | Queries the RPM package database. |
| `-q` | Selects query mode. |
| `zip` | The package name to query. |

ZIP was already installed, so manual installation was unnecessary. The command
checks package metadata rather than proving that the executable runs, but the
later archive creation provided that runtime confirmation.

A production playbook would normally install the required package declaratively
through the configuration management tool or a golden image, rather than assuming
that every server already has it.

### Step 3 — Inspect Directory Permissions

```bash
ls -ld /scripts /archives /var/www/html/official
```

Confirmed state:

| Directory | Permissions | Owner |
|---|---|---|
| `/scripts` | `777` | `root` |
| `/archives` | `777` | `root` |
| `/var/www/html/official` | `755` | `root` |

| Component | Purpose |
|---|---|
| `ls` | Lists directory entries. |
| `-l` | Uses the long listing format. |
| `-d` | Displays the directory itself rather than its contents. |

No permission modifications were necessary. The preconfigured mode `777` on
`/scripts` and `/archives` allowed the `banner` account to create the script and
the local archive without `sudo`, and allowed `natasha` to write to the remote
archive directory.

Mode `777` grants read, write and execute permission to the owner, group and
others. It was preconfigured in the training environment and is not a recommended
production permission model. A world-writable archive directory allows any local
account to add, replace or remove backup files. Production designs normally use
dedicated groups, a restrictive `umask`, directory ownership by a backup service
account and modes such as `750` or `770`.

The source directory was owned by `root` with mode `755`. The `banner` account
could read and traverse it through the "other" permission class, which is
sufficient for creating an archive. Write access to the website content was not
required for the backup and was not granted.

### Step 4 — Check for Existing SSH Keys

```bash
ls -la ~/.ssh
```

The directory did not exist. The `-a` option includes hidden entries, which is
necessary because the `.ssh` directory and its files begin with a dot. The `-l`
option displays ownership and permissions, which matter for SSH key security.

No existing key pair was present, so a new one was generated rather than
overwriting or reusing an unknown credential.

### Step 5 — Generate an ED25519 SSH Key Pair

```bash
ssh-keygen -t ed25519
```

The default file location was accepted and an empty passphrase was used so that
the backup could run unattended in the lab.

Generated files:

- `/home/banner/.ssh/id_ed25519` — the private key.
- `/home/banner/.ssh/id_ed25519.pub` — the public key.

| Component | Purpose |
|---|---|
| `ssh-keygen` | Generates, manages and converts SSH key material. |
| `-t ed25519` | Selects the ED25519 key type. |

ED25519 is a modern public-key signature algorithm based on Edwards-curve
cryptography. It produces compact keys and signatures and is widely supported by
current OpenSSH releases.

A key pair is asymmetric: the two files are mathematically related but cannot be
substituted for one another. The **public key** may be copied to destination
accounts and is not secret. The **private key** proves the client's identity and
must remain on the source host, readable only by its owner. Publishing or copying
the private key would allow another party to impersonate the `banner` account
wherever that key is trusted.

The empty passphrase is a deliberate lab trade-off. It allows non-interactive
execution without an agent, but it also means that anyone who obtains the private
key file can use it without a second factor. Production unattended automation
usually protects such keys with strict file permissions, a dedicated service
account, restricted destination privileges and often a passphrase supplied through
an SSH agent or secrets manager.

### Step 6 — Configure Passwordless Authentication

```bash
ssh-copy-id natasha@ststor01
```

Banner's public key was installed in Natasha's `~/.ssh/authorized_keys` on the
Storage Server. The initial `ssh-copy-id` connection normally uses password
authentication to reach the destination account unless another mechanism is
already available; after the public key was installed, later connections could
authenticate with the key instead.

The public key is safe to distribute. The private key was never copied to the
Storage Server.

Non-interactive authentication was then tested explicitly:

```bash
ssh -o BatchMode=yes natasha@ststor01
```

| Component | Purpose |
|---|---|
| `ssh` | Opens a secure remote shell or runs a remote command. |
| `-o BatchMode=yes` | Disables interactive prompts such as password entry. |
| `natasha@ststor01` | Destination account and host. |

`BatchMode=yes` is an important test because it distinguishes genuine key-based
authentication from a connection that silently falls back to a password prompt. If
the key were not accepted, the connection would fail instead of waiting for input.

The remote directory was inspected:

```bash
ls -ld /archives
```

The remote directory had mode `777`, permitting Natasha to write the archive. The
same production caveat applies: a world-writable archive directory is convenient
in a lab but weakens the integrity of stored backups.

The session was then closed:

```bash
exit
```

This returned to App Server 3, where the script would be created and executed.

Passwordless SSH means that authentication does not require an interactive
password. It does **not** mean unauthenticated access: the client still proves
possession of the private key, and the server still checks that the matching
public key is authorised for the account.

### Step 7 — Create the Bash Script

```bash
vi /scripts/official_archive.sh
```

The actual final implementation was:

```bash
#!/bin/bash

set -e

zip -r /archives/xfusioncorp_official.zip /var/www/html/official

scp -o BatchMode=yes /archives/xfusioncorp_official.zip natasha@ststor01:/archives/
```

The same script is preserved as a standalone file at
[`official_archive.sh`](official_archive.sh).

#### Line-by-line explanation

| Line | Explanation |
|---|---|
| `#!/bin/bash` | Shebang. It tells the kernel to execute the file with the Bash interpreter at `/bin/bash` when the script is run directly. |
| `set -e` | Instructs Bash to exit when a command returns a non-zero status, subject to the shell's documented exceptions. This prevents the script from continuing to transfer an archive that was never created correctly. |
| `zip -r ...` | Creates a ZIP archive recursively. `-r` includes the source directory and everything beneath it. |
| `scp ...` | Copies the completed archive to the Storage Server over SSH. |
| `-o BatchMode=yes` | Prevents SCP from prompting for a password or host-key confirmation, which is required for unattended execution. |

`zip -r /archives/xfusioncorp_official.zip /var/www/html/official` stores the
absolute path structure inside the archive. Extracting it recreates
`var/www/html/official/...` relative to the extraction directory. This is why the
archive contents include `var/www/html/official/index.html` rather than only
`index.html`.

The script deliberately excludes:

- `sudo`, because the required directories were already accessible to `banner`.
- Package installation, because ZIP was a prerequisite.
- Directory creation, because `/archives` already existed locally and remotely.
- SSH key generation, because authentication was configured once in advance.

Mixing environment setup into a recurring backup job would make the job slower,
more privileged than necessary and harder to reason about when it fails.

### Step 8 — Configure Executable Permissions

```bash
chmod 755 /scripts/official_archive.sh

ls -l /scripts/official_archive.sh
```

| Component | Purpose |
|---|---|
| `chmod` | Changes file mode bits. |
| `755` | Sets owner `rwx`, group `r-x` and others `r-x`. |
| `ls -l` | Displays the resulting permissions, owner, group, size and name. |

Numeric mode notation sums the permission values for each class:

| Value | Permission | Symbol |
|---:|---|---|
| `4` | Read | `r` |
| `2` | Write | `w` |
| `1` | Execute | `x` |

The three digits represent owner, group and others in that order. `755` is
therefore `4+2+1` for the owner, `4+1` for the group and `4+1` for others.

Execute permission is required to run the file directly as
`/scripts/official_archive.sh`. Without it, the shell would report a permission
denied error. Read permission is also required because the interpreter must read
the script contents.

### Step 9 — Validate Script Syntax

```bash
bash -n /scripts/official_archive.sh
```

| Component | Purpose |
|---|---|
| `bash` | Invokes the Bash interpreter. |
| `-n` | Reads commands and checks syntax without executing them. |
| `/scripts/official_archive.sh` | The script to check. |

No syntax errors were reported.

Syntax validation and runtime validation answer different questions. `bash -n`
confirms that the script is grammatically valid Bash. It does not prove that the
paths exist, that the user has permission, that the ZIP utility works, that SSH
authentication succeeds or that the remote host is reachable. Those are runtime
conditions and were tested by executing the script.

### Step 10 — Execute the Script

```bash
/scripts/official_archive.sh
```

Successful execution created an archive containing:

- `var/www/html/official/`
- `var/www/html/official/index.html`
- `var/www/html/official/.gitkeep`

The SCP transfer completed at 100% without prompting for a password. The absence
of a prompt confirmed that the preconfigured key authentication was being used in
the same non-interactive way as the `BatchMode` test.

Because `set -e` was present, a failed archive creation would have stopped the
script before the transfer. This ordering matters: the script should not send a
stale or partial archive simply because the copy command would otherwise still
run.

### Step 11 — Verify Both Archives

Local verification:

```bash
ls -lh /archives/xfusioncorp_official.zip
```

Remote verification:

```bash
ssh -o BatchMode=yes natasha@ststor01 'ls -lh /archives/xfusioncorp_official.zip'
```

Confirmed results:

| Attribute | Local archive | Remote archive |
|---|---|---|
| Size | 616 bytes | 616 bytes |
| Owner | `banner` | `natasha` |
| Permissions | `644` | `644` |
| Location | `/archives/` | `/archives/` |

The `-h` option makes `ls` display human-readable sizes. A matching size is a
useful first check, but it does not prove that the contents are identical: two
different files can have the same length. The checksum comparison in the next step
provides stronger evidence.

The owner differs because each file was created by the account that wrote it:
`banner` created the local archive and `natasha` received the remote copy. The
mode `644` means the owner can read and write, while group and others can read.

### Step 12 — Verify Transfer Integrity

Local checksum:

```bash
sha256sum /archives/xfusioncorp_official.zip
```

Remote checksum:

```bash
ssh -o BatchMode=yes natasha@ststor01 'sha256sum /archives/xfusioncorp_official.zip'
```

The local and remote SHA-256 checksums matched, confirming that the archive
contents were identical after transfer. The exact hash value is deliberately not
published in this repository.

| Component | Purpose |
|---|---|
| `sha256sum` | Computes a SHA-256 message digest for a file. |
| `ssh ... 'command'` | Runs a single command on the remote host and returns its output. |

SHA-256 produces a fixed-length 256-bit digest. A small change in the input
normally produces a very different digest, so matching digests provide strong
evidence that the two files are byte-for-byte identical. This is not a substitute
for a restore test: it proves that the copy matches the source, not that the
archive can be restored successfully or that it contains the expected data.

## Troubleshooting and Diagnostic Considerations

No script failure occurred during the completed App Server 3 implementation. The
main environment issue was the earlier App Server 2 attempt, which was interrupted
by an unresponsive lab terminal. The environment was restarted and the assignment
was reissued against App Server 3. The interrupted attempt is not treated as a
completed task or as evidence of a script defect.

The following table records useful diagnostic checks for this workflow. These are
general troubleshooting considerations, not additional failures that were
observed.

| Symptom | Useful diagnostic checks |
|---|---|
| `zip: command not found` | Confirm the package with `rpm -q zip` and install it through the approved package-management process. |
| Cannot create the local archive | Check `ls -ld /archives` and confirm the executing account has write permission. Do not default to `sudo` before understanding the permission problem. |
| `Permission denied` when running the script | Confirm the script is executable with `ls -l` and correct it with `chmod 755` if appropriate. |
| `Host key verification failed` | Verify the remote host key through a trusted channel and update `known_hosts`. Do not disable host-key checking as a routine workaround. |
| A password prompt appears during automation | Confirm the public key is present in the destination `authorized_keys`, that the correct account and host are used, and that `.ssh` and `authorized_keys` permissions are valid. |
| Remote write fails | Inspect the remote directory with `ls -ld /archives` and confirm the destination account can write to it. |
| SCP reports success but checksums differ | Re-run the transfer and compare `sha256sum` output. Investigate storage errors, truncation or transfer interruption. |
| The archive contains files that were deleted from the source | Remember that `zip -r` can update an existing archive without removing stale entries. Create a fresh archive for each run. |
| The script works interactively but fails when scheduled | Check the scheduler environment, use absolute paths and review the job's captured output and exit status. |

Diagnosis should proceed from evidence. A permission error, an authentication
failure and a missing package are different problems and should not be treated as
interchangeable reasons to weaken security controls.

## Technical Concepts and Knowledge Gained

### 1. Bash Scripting and Automation

Bash is both an interactive shell and a scripting language. A script records a
sequence of commands so that the same operation can be repeated consistently.

Automation reduces manual error, makes the procedure reviewable and allows the
task to be scheduled. The script in this assignment is intentionally linear:
archive, then transfer. More advanced scripts add logging, locking, retention and
error reporting.

### 2. Archives versus Compression

An archive combines multiple files and directories into a single container.
Compression reduces the size of the stored data. The two ideas are related but
distinct.

| Concept | Purpose |
|---|---|
| Archive | Groups files and directory structure into one file. |
| Compression | Encodes data to reduce size. |
| ZIP | A format that supports both archiving and compression. |

A ZIP file is convenient because it preserves paths and can be extracted on many
operating systems. A tar archive is also common on Linux; it is often combined
with gzip or another compressor.

### 3. Full versus Incremental Backups

| Backup type | Description | Trade-off |
|---|---|---|
| Full | Captures the entire selected data set. | Simple to restore, but larger and slower. |
| Incremental | Captures changes since the previous backup. | Smaller and faster, but restore depends on a chain of backups. |
| Differential | Captures changes since the last full backup. | Larger than incremental, but simpler to restore. |

This assignment produced a full archive of the website directory on every run.
That is simple and robust for a small static site. For larger data sets, a
production design might combine periodic full backups with incremental or
snapshot-based backups.

### 4. Local versus Remote Backups

A local backup protects against some mistakes, such as deleting a file and then
restoring it from another directory on the same server. It does not protect
against loss of the whole server, its disk or its filesystem.

A remote backup places a second copy on independent infrastructure. This provides
protection against certain local server failures, but only if the remote copy is
itself protected, monitored and tested. A remote backup on the same physical host,
the same storage array or the same failure domain would not provide the intended
separation.

### 5. SSH Public-Key Authentication

SSH public-key authentication replaces the account password with a cryptographic
proof of possession of a private key. The server stores the corresponding public
key in the account's `authorized_keys` file.

The private key never travels over the network. The client signs a challenge, and
the server verifies the signature with the public key. This is more resistant to
password guessing and avoids transmitting a reusable password.

### 6. ED25519 Key Pairs

ED25519 is an elliptic-curve signature scheme. It is valued for compact keys,
fast signing and verification, and strong security at a small key size. It is a
good default for new OpenSSH deployments where compatibility allows.

Key type selection is not the only security decision. Key storage, file
permissions, passphrase protection, rotation and revocation all matter.

### 7. Passwordless versus Unauthenticated Access

"Passwordless SSH" is sometimes misunderstood as access without authentication.
It is not. The client still authenticates, but it uses a key instead of a
password. `BatchMode=yes` makes the distinction visible by refusing to fall back
to an interactive prompt.

Unauthenticated access would mean no credential check at all, which is not what
was configured and would be unsafe.

### 8. SCP versus SSH, cp, mv and rsync

| Tool | Primary purpose |
|---|---|
| `ssh` | Secure remote shell and remote command execution. |
| `scp` | Secure copy of files between hosts over SSH. |
| `cp` | Local filesystem copy. |
| `mv` | Local move or rename. |
| `rsync` | Efficient synchronisation, with delta transfer and many options. |

`scp` was appropriate because the task required a straightforward copy of one
completed archive. `rsync` would be more suitable for large, repeated transfers
because it can transfer only differences and supports resumption and detailed
preservation options. `cp` and `mv` cannot cross hosts by themselves.

Modern OpenSSH `scp` uses the SFTP protocol by default in many distributions. The
user-facing command remains a secure copy, but the underlying transport details
can differ between versions.

### 9. Linux Ownership and Permissions

Linux permissions are evaluated by matching the process identity to the file's
owner, group or "other" class. The first matching class applies.

| Mode | Symbolic | Meaning |
|---:|---|---|
| `644` | `rw-r--r--` | Owner read/write; group and others read. |
| `755` | `rwxr-xr-x` | Owner read/write/execute; group and others read/execute. |
| `777` | `rwxrwxrwx` | Everyone read/write/execute. |

The lab's `777` directories were convenient but weak. Production backups should
not be writable by every account on the host, because an attacker or accidental
process could alter or delete the backups.

### 10. Non-Interactive Execution

Unattended execution requires that every command can complete without waiting for
input. That means:

- Key-based authentication instead of a password prompt.
- `BatchMode=yes` to fail fast if authentication is not possible.
- Host-key trust configured in advance, so the client does not ask for
  confirmation.
- Absolute paths, because the scheduler's environment may differ from an
  interactive shell.

Non-interactive jobs should also produce useful exit statuses and logs, otherwise
a silent failure may go unnoticed.

### 11. Error Handling and Exit Statuses

A process returns an exit status to its parent. Zero conventionally means success;
non-zero generally indicates failure.

`set -e` makes the script exit when a command fails, with documented exceptions
such as commands used in certain conditional contexts. It is a useful safety net
for a short linear script, but it is not a complete error-handling strategy.
Production scripts often add explicit checks, traps, logging and cleanup.

The script's ordering is itself a form of error handling: the archive is created
before it is transferred, so a failed archive step prevents an invalid transfer.

### 12. SHA-256 Checksums and File Integrity

A cryptographic hash function maps data of arbitrary length to a fixed-length
digest. SHA-256 is widely used for integrity verification.

Matching digests on the source and destination provide strong evidence that the
files are identical. They do not provide confidentiality, prove who created the
file or replace access controls. For stronger assurance, a production design
might also sign backups or store checksums in a trusted location.

### 13. Prerequisite Configuration versus Script Execution

This assignment clearly separated one-time preparation from repeated execution:

| Prerequisite | Repeated script work |
|---|---|
| Install or verify ZIP | Create the archive |
| Generate the SSH key pair | Copy the archive |
| Install the public key on the destination | Report success or failure |
| Confirm directory permissions | — |

This separation makes the backup job simpler, less privileged and easier to test.
It also means the prerequisites must be managed and monitored separately, because
the script will fail if they are missing.

### 14. Why Remote Backups Help

Remote backups protect against failure modes that a local copy cannot survive:

- Loss of the application server.
- Corruption or failure of its local disk.
- Accidental deletion of the local archive directory.
- Ransomware or malicious deletion that reaches local storage.
- Some site-level incidents, if the remote copy is in a different failure domain.

They do not automatically protect against:

- An error that corrupts the source before the backup runs.
- A compromised backup account that can delete remote copies.
- A backup that is never tested.
- A remote copy stored in the same failure domain as the source.

## Production Considerations

The following are proposed improvements, not features implemented during today's
lab.

### Least-Privilege Permissions

Replace world-writable directories with ownership by a dedicated backup group and
modes such as `750` or `770`. The source account should have read-only access to
the website content and write access only to the archive directory. The
destination account should be able to write backups but should not have broader
administrative access.

### Dedicated Backup Service Accounts

Run the backup under a dedicated service identity rather than a human account.
Restrict its SSH key, its `sudo` rights (ideally none), its filesystem access and
its ability to log in interactively. This limits the blast radius if the account
or key is compromised.

### Secure SSH Key Management

Protect private keys with strict ownership and mode `600`. Prefer a passphrase
with an SSH agent or a secrets manager. Rotate keys periodically, remove revoked
keys from every destination `authorized_keys` file and avoid sharing one key
across unrelated trust boundaries.

### Trusted SSH Host-Key Verification

`BatchMode=yes` prevents prompts, but the client must already trust the remote
host key. Production automation should use a managed `known_hosts` entry or a
trusted host-key mechanism. Disabling host-key checking (`StrictHostKeyChecking=no`)
weakens protection against man-in-the-middle attacks and should not be a default
workaround.

### Timestamped Backups

A fixed filename such as `xfusioncorp_official.zip` is overwritten on every run.
Timestamped names such as `official-YYYY-MM-DDTHH-MM-SS.zip` preserve multiple
recovery points. Timestamps should use a consistent timezone and format.

### Backup Retention Policies

Define how long backups are kept and how many copies are retained. Retention
should reflect recovery objectives, legal or regulatory requirements and storage
cost. A common pattern is daily, weekly and monthly tiers with automated pruning.

### Logging and Monitoring

Record start time, completion time, archive size, checksum result, transfer
status and any error output. Send failures to monitoring so that a broken backup
is detected before it is needed. A backup that silently stops running is worse
than no backup, because it creates false confidence.

### Scheduled Execution

Use `cron` or a `systemd` timer to run the script automatically. The schedule
should avoid peak load, use absolute paths and account for the limited environment
of scheduled jobs. A systemd timer can provide better logging, dependency
handling and missed-run behaviour than a simple cron entry.

### Encryption at Rest

ZIP archives can be encrypted, or the archive can be stored on encrypted storage.
Encryption protects backup data if the storage medium or remote host is
compromised. Key management is part of the design; an encryption key stored beside
the backup provides little protection.

### Restore Testing

A backup is only proven when it can be restored. Production procedures should
periodically extract an archive into a temporary location, verify expected files
and, where appropriate, test the application against the restored content.

### Atomic File Replacement

Writing directly to the final backup path can leave a partial file if the process
is interrupted. A safer pattern is to write to a temporary file, verify it and
then rename it into place. On the same filesystem, a rename is atomic and replaces
the previous file cleanly.

### Stale Entries in Repeated ZIP Archives

Running `zip -r` against an existing archive updates it but does not necessarily
remove entries for source files that have since been deleted. Over time, the
archive can contain stale content that no longer exists on the website.

A production implementation should create a fresh temporary archive for each run
and then replace the previous backup, rather than updating an existing archive in
place. This ensures that the backup reflects the current source tree.

### Off-Site Storage and Disaster Recovery

A copy on another server in the same datacenter is better than a local-only copy,
but it is still exposed to site-level failures. A mature design adds off-site or
cross-region storage, documented recovery objectives, restore runbooks and
periodic disaster-recovery exercises.

## Verification Summary

| Requirement | Result |
|---|---|
| Correct source server | Confirmed: `stapp03` |
| Correct source account | Confirmed: `banner` |
| ZIP available | Confirmed: `zip-3.0-35.el9.x86_64` |
| Source directory readable | Confirmed |
| Local archive created | Confirmed |
| Archive contains expected paths | Confirmed |
| Passwordless SSH configured | Confirmed |
| Non-interactive authentication | Confirmed with `BatchMode=yes` |
| Remote archive created | Confirmed |
| Local and remote sizes match | Confirmed: 616 bytes |
| Local and remote checksums match | Confirmed |
| Script syntax valid | Confirmed with `bash -n` |
| Script executable | Confirmed with mode `755` |
| Script executed without `sudo` | Confirmed |
| Restore test performed | Not performed |
| Scheduled execution configured | Not performed |
| Official KodeKloud assessment | Not independently captured |

## Key Takeaways

- A backup script should do one job well; environment preparation belongs
  elsewhere.
- Public-key authentication proves identity without transmitting a password, and
  `BatchMode=yes` prevents accidental password fallback.
- The private key must remain on the source host and be protected; only the public
  key is distributed.
- `set -e` is a useful safety net for a short linear script, but it is not a full
  error-handling strategy.
- A matching file size is weak evidence; a matching SHA-256 checksum is stronger.
- A checksum proves the copy matches, not that the backup can be restored.
- World-writable directories are a lab convenience, not a production permission
  model.
- Repeated `zip -r` updates can retain stale entries; a fresh archive is safer.
- Remote storage protects against some local failures only if it is genuinely
  independent and tested.

## Skills Acquired

- Bash scripting and automation.
- ZIP archive creation.
- Linux file and directory permission analysis.
- SSH key generation with ED25519.
- Public-key authentication configuration with `ssh-copy-id`.
- Non-interactive SSH testing with `BatchMode`.
- Secure file transfer with SCP.
- Shell syntax validation with `bash -n`.
- SHA-256 integrity verification.
- Local and remote backup verification.
- Backup design and production hardening considerations.

## Potential CV Achievement

Implemented and validated an automated Linux website backup workflow using Bash,
recursive ZIP archiving, ED25519 SSH authentication and secure remote file
transfer, verifying backup integrity through SHA-256 checksums.

## Related References

- [Linux Administration Fundamentals](../../resources/linux-administration-fundamentals.md)
- [Linux Command Reference](../../resources/linux-command-reference.md)
- [Networking Fundamentals](../../resources/networking-fundamentals.md)
- [Linux Day 04 — Bash Script Execution Permissions](../day-04/README.md)
- [Linux Day 06 — Cron Job Scheduling Across Application Servers](../day-06/README.md)
- [Linux Day 07 — Passwordless SSH Authentication from a Jump Host](../day-07/README.md)
- [Linux and System Administration Track](../README.md)
- [Main Portfolio README](../../README.md)
- [Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [OpenSSH ssh-keygen manual](https://man.openbsd.org/ssh-keygen)
- [ssh-copy-id manual](https://man7.org/linux/man-pages/man1/ssh-copy-id.1.html)
- [OpenSSH ssh manual](https://man.openbsd.org/ssh)
- [OpenSSH scp manual](https://man.openbsd.org/scp)
- [GNU Coreutils chmod invocation](https://www.gnu.org/software/coreutils/manual/html_node/chmod-invocation.html)
- [GNU Coreutils sha2 utilities](https://www.gnu.org/software/coreutils/manual/html_node/sha2-utilities.html)
- [Info-ZIP documentation](https://infozip.sourceforge.net/)
- [crontab manual](https://man7.org/linux/man-pages/man5/crontab.5.html)
- [systemd.timer manual](https://www.freedesktop.org/software/systemd/man/latest/systemd.timer.html)
