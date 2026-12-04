# Linux Administration Fundamentals

A cumulative reference of Linux administration and security concepts covered in
the 100 Days of DevOps assignments. Detailed implementations remain in each
assignment README.

## Linux Identity and Access Management

- **User accounts** provide an identity for people, applications or services.
  Each account has a username, UID, primary GID, home directory and login shell.
- **Service accounts** run automated workloads and usually do not need an
  interactive shell. Assigning `/sbin/nologin` prevents ordinary interactive
  login while still allowing processes to run under that identity.
- **Temporary access** can be enforced with an account expiration date. Account
  expiration is distinct from password expiration and does not delete the account
  or its files.
- **Account lifecycle management** covers creation, permission assignment, active
  use, review, expiration and removal.
- **Authentication** verifies identity; **authorisation** determines permitted
  actions; **privilege escalation** obtains elevated rights through an authorised
  mechanism such as `sudo`.

Related assignments: [Day 01](../linux-devops/day-01/README.md),
[Day 02](../linux-devops/day-02/README.md),
[Day 03](../linux-devops/day-03/README.md).

## Linux Server Administration

- **SSH** provides encrypted remote administration. The client configuration
  (`/etc/ssh/ssh_config`) controls outgoing connections; the server configuration
  (`/etc/ssh/sshd_config`) controls incoming connections.
- **Jump hosts** provide a controlled intermediate point for accessing
  infrastructure.
- **Configuration backups** preserve a known-good copy before changes and support
  rollback planning.
- **Validation before restart** reduces the risk of applying a broken
  configuration to a critical service.
- **Systemd** manages service startup, shutdown and runtime state through
  `systemctl`.
- **Verification** should confirm both service health and actual connectivity, not
  only the contents of a configuration file.

Related assignments: [Day 03](../linux-devops/day-03/README.md),
[Day 06](../linux-devops/day-06/README.md).

## SSH Key-Based Authentication

SSH key-based authentication uses an asymmetric key pair instead of an account
password. The client keeps the private key; the destination account stores the
matching public key in `~/.ssh/authorized_keys`.

- The private key must remain confidential and be readable only by its owner
  (normally mode `600`). It is never copied to a destination server.
- The public key is not secret and may be installed on many destination accounts.
- `ssh-copy-id user@host` installs the local public key in the destination
  account's `authorized_keys`. The first connection still requires the account
  password unless another authentication mechanism is already available.
- `ssh-keygen -t ed25519` generates a modern Edwards-curve key pair. ED25519 keys
  and signatures are compact and efficient compared with RSA at comparable
  security levels.
- RSA remains widely supported and may be required for compatibility or by a task
  specification. Key size affects security and performance.
- The client proves possession of the private key cryptographically; the private
  key itself is not transmitted to the server.
- `authorized_keys` controls which public keys may authenticate to an account.
  `known_hosts` records remote host keys so the client can detect unexpected
  server identity changes. They serve opposite directions of trust.
- Adding a public key does not disable password authentication. Changing
  `PasswordAuthentication` or `PermitRootLogin` in `sshd_config` is a separate,
  service-wide change that requires validation and a restart.
- Passwordless SSH and passwordless sudo are independent mechanisms. SSH
  authentication does not grant administrative privileges by itself.
- `ssh -o BatchMode=yes user@host command` disables interactive prompts and is
  useful for testing whether unattended automation can authenticate.
- A single key trusted by many hosts increases blast radius. Isolate credentials
  by trust boundary, rotate keys, revoke removed keys from every
  `authorized_keys` file and restrict network access to SSH.
- Empty-passphrase private keys simplify unattended automation but remove a layer
  of protection. Protect them with strict file permissions, secure storage and
  least-privilege destination accounts.

Related assignments: [Day 07](../linux-devops/day-07/README.md),
[Day 10](../linux-devops/day-10/README.md).

## Linux Task Automation and Scheduling

- **Cron** is the traditional Linux scheduling mechanism. **Cronie** is a package
  that provides the implementation, **crond** is the background daemon and
  **crontab** is both the schedule and the utility used to manage it.
- **Anacron** complements cron by running periodic jobs that may have been missed
  while a system was unavailable.
- A user crontab has five scheduling fields followed by a command:
  minute, hour, day of month, month and day of week.
- Operators include `*` (every value), `/` (step), `,` (list) and `-` (range).
  Traditional cron generally uses OR matching when both day-of-month and
  day-of-week are restricted.
- `crontab -e` validates and installs the edited schedule automatically; a
  service restart is not required. `crontab -l` lists the installed schedule.
- Root's personal crontab runs commands with root privileges. System-wide
  crontabs in `/etc/crontab` and `/etc/cron.d/` include a username field.
- **Daemons** are background processes. Installing a package does not necessarily
  start its daemon, and starting a daemon does not necessarily enable it at boot.
- **Active** describes the current runtime state; **enabled** describes persistent
  startup configuration. `systemctl is-active` and `systemctl is-enabled` check
  these separately.
- **Journald** records service logs. `journalctl -u <unit>` filters by unit,
  `--no-pager` prints directly and `-n` limits the number of entries.
- **Standard streams** are standard input (`0`), standard output (`1`) and
  standard error (`2`). `>` creates or truncates a file, while `>>` appends.
- Production jobs should use absolute paths, account for cron's limited
  environment, apply least privilege, log results, avoid unnecessary root
  execution and protect output files in world-writable directories.
- Repeating identical manual work across many servers highlights the value of
  configuration management and orchestration tools such as Ansible.

Related assignments: [Day 06](../linux-devops/day-06/README.md),
[Day 10](../linux-devops/day-10/README.md).

## Backup Automation, Archives and Integrity

Backups protect data against accidental deletion, corruption, failed changes and
loss of a server. A backup is only useful if it can be restored, so creation and
verification are both part of the process.

| Concept | Meaning |
|---|---|
| Archive | Groups files and directory structure into one container. |
| Compression | Encodes data to reduce size. |
| Full backup | Captures the entire selected data set. |
| Incremental backup | Captures changes since the previous backup. |
| Differential backup | Captures changes since the last full backup. |
| Local backup | Stored on the same host as the source. |
| Remote backup | Stored on independent infrastructure. |

ZIP supports archiving and compression. `zip -r` includes a directory and its
contents recursively. Tar combined with gzip is another common Linux approach.

A local backup helps with some file-level mistakes but does not survive loss of
the host or its disk. A remote backup protects against more local failure modes,
provided the remote copy is genuinely independent, monitored and tested.

### SSH-based transfer

- `scp` copies files between hosts over SSH. It is suitable for a single completed
  archive.
- `rsync` is better suited to large or repeated transfers because it can transfer
  differences and resume interrupted work.
- `cp` and `mv` operate on the local filesystem and do not cross hosts by
  themselves.
- `ssh -o BatchMode=yes` disables interactive prompts and is useful for testing
  unattended authentication.
- Passwordless SSH still authenticates with a key; it is not unauthenticated
  access.
- The client must trust the remote host key in advance for unattended execution.
  Disabling host-key verification weakens protection against man-in-the-middle
  attacks.

### Integrity verification

`sha256sum` computes a SHA-256 digest. Matching digests on the source and
destination provide strong evidence that the copies are byte-for-byte identical.
A matching file size is weaker evidence because different files can have the same
length. A checksum proves the copy matches the source, not that the archive can be
restored or that it contains the expected data.

### Production backup design

- Use least-privilege permissions and dedicated backup service accounts.
- Protect private keys and manage host-key trust.
- Use timestamped backups and a defined retention policy.
- Log results and alert on failure.
- Schedule execution with cron or a systemd timer.
- Encrypt backups at rest.
- Test restores periodically.
- Write to a temporary file and rename atomically where possible.
- Store a copy off-site or in a separate failure domain.
- Create a fresh archive rather than updating an existing ZIP in place, because
  `zip -r` can retain stale entries for deleted source files.

Related assignments: [Day 10](../linux-devops/day-10/README.md),
[Day 07](../linux-devops/day-07/README.md).

## Linux Infrastructure Security

- **Direct root SSH login** increases exposure. `PermitRootLogin no` restricts
  direct privileged authentication without disabling the root account.
- **Individual administrative accounts** with controlled `sudo` access improve
  accountability and support auditing.
- **File ownership** determines which permission category applies to a user.
- **Permission categories** are owner (`u`), group (`g`) and others (`o`), with
  `a` representing all three.
- **Permission values** are read (`4`), write (`2`) and execute (`1`). Symbolic
  notation supports targeted changes; numerical notation sets the bits for all
  three categories.
- **Bash scripts** generally require read and execute permissions for ordinary
  direct execution. Execute permission alone may be insufficient because the
  interpreter must read the script.
- **The principle of least privilege** requires granting only the permissions
  needed for the intended function. For example, a shared backup script can be
  made readable and executable (`555`) without granting write access.

Related assignments: [Day 03](../linux-devops/day-03/README.md),
[Day 04](../linux-devops/day-04/README.md),
[Day 06](../linux-devops/day-06/README.md),
[Day 07](../linux-devops/day-07/README.md),
[Day 09](../linux-devops/day-09/README.md).

## SELinux and Mandatory Access Control

- **SELinux** (Security-Enhanced Linux) is a kernel security mechanism that
  implements Mandatory Access Control through centrally defined policy.
- **DAC** (Discretionary Access Control) is the traditional ownership and
  permission model. File owners can generally change permissions with `chmod` and
  `chown`.
- **MAC** (Mandatory Access Control) adds policy decisions based on security
  contexts. Changing ordinary permission bits does not override a restrictive
  SELinux policy.
- Both layers must allow an operation when SELinux is enforcing. This is an
  example of defence in depth.
- SELinux modes are **enforcing** (policy loaded and violations blocked),
  **permissive** (policy loaded and violations logged but generally allowed) and
  **disabled** (no policy loaded or enforced).
- SELinux labels have the form `user:role:type:level`, for example
  `system_u:object_r:httpd_sys_content_t:s0`. The **type** component is central to
  type enforcement.
- Common process domains and resource types include `httpd_t` for the Apache
  process, `httpd_sys_content_t` for web content, `user_home_t` for home
  directories, `shadow_t` for shadow password data and `mysqld_db_t` for MySQL
  data.
- **Runtime state** (`sestatus`, `getenforce`) describes the current kernel
  behaviour. **Persistent configuration** (`/etc/selinux/config`) describes what
  should happen after the next boot. The two can disagree.
- The `SELINUX=` setting accepts `enforcing`, `permissive` or `disabled`.
  `SELINUXTYPE=targeted` selects the targeted policy.
- On RHEL 9-based systems, `SELINUX=disabled` prevents policy loading but may not
  remove every kernel hook. Complete kernel-level disabling can be requested with
  the boot parameter `selinux=0`, applied through a tool such as `grubby`. That is
  a separate change from editing `/etc/selinux/config`.
- Installing packages and management utilities does not prove that enforcement is
  active. Package availability, policy loading and kernel configuration are
  distinct.
- A controlled rollout installs packages first, reviews application requirements,
  prepares policy and labels, tests in permissive mode and only then enables
  enforcing mode with monitoring.
- Back up `/etc/selinux/config` before editing it, and respect approved
  maintenance windows rather than rebooting a server without authorisation.

Related assignment: [Day 05](../linux-devops/day-05/README.md).

## MariaDB, systemd Diagnostics and Incident Recovery

MariaDB is a relational database management system. Applications connect to the
MariaDB service, send SQL statements and receive results. The `mariadbd` process
is the database daemon; `/var/lib/mysql` is the usual data directory and the
`mysql` account is the dedicated service identity.

| Concept | Meaning |
|---|---|
| Database | Organised collection of persistent information. |
| DBMS | Software that manages stored information. |
| RDBMS | Relational database management system. |
| SQL | Structured Query Language used to define and query relational data. |
| Database server | Host providing the database service. |
| Database client | Application or utility that communicates with the database. |

A database service can be running while the application is still unable to use it.
Connectivity should be checked in layers: service state, process, listening
socket, network reachability, authentication, authorisation and application
behaviour. A successful local `SELECT 1;` proves that the engine can accept a
client connection and execute a statement; it does not prove that the application's
database, credentials or remote path are correct.

### systemd service diagnostics

- `systemctl status <unit>` reports the unit's loaded state, active state, main
  process and recent log lines.
- `systemctl is-active <unit>` reports runtime activity.
- `systemctl is-enabled <unit>` reports boot-time enablement.
- `journalctl -u <unit> -n 50 --no-pager` shows the latest 50 journal entries for
  the unit without opening a pager.
- A journal result of `-- No entries --` means no matching entries were available
  in the queried scope. It does not by itself explain why a service is down.
- Runtime state and enablement are separate. A service can be running but
  disabled, or enabled but inactive.
- States include active, inactive, failed, activating, deactivating and loaded.
  Enablement states include enabled, disabled and preset.

### Preparation stages and exit status

Service units can run commands before the main process:

| Directive | Responsibility |
|---|---|
| `ExecStartPre` | Preparation before the main service starts. |
| `ExecStart` | Launches the main service process. |
| `ExecStartPost` | Additional operations after startup. |
| `MainPID` | Identifies the main process. |

A failing preparation command can prevent the main daemon from starting. An exit
status of zero normally indicates success; a non-zero status generally indicates
failure or an application-defined condition. MariaDB uses preparation stages for
socket checking, data-directory preparation and post-start upgrade checks.

### Ownership, permissions and minimal remediation

Linux evaluates owner, group and other permission classes. For a directory, read
allows entries to be listed, write allows entries to be created or removed, and
execute allows traversal. Mode `755` is `rwx r-x r-x`.

`chown` changes ownership, `chmod` changes permission bits and `chgrp` changes
group ownership. A directory owned by `root:mysql` with mode `755` does not give
the `mysql` service account write access through the group class. Changing the
owner to `mysql:mysql` allows the existing owner `rwx` bits to apply, without
changing the mode.

Prefer a targeted change such as `chown mysql:mysql /var/lib/mysql` when only that
directory is implicated. Recursive changes affect every file and subdirectory and
should be justified by evidence. Broad workarounds such as `chmod 777` increase
exposure and are not equivalent to correcting ownership.

### Sockets and SQL verification

`ss -tlnp` displays TCP listening sockets with numerical addresses and process
information where permitted. A line such as `LISTEN 0 80 *:3306 *:*` describes a
listener, its queue values and its address. The process name and PID should match
the expected service. A wildcard bind address does not prove unrestricted remote
access because routing, firewalls, authentication and authorisation still apply.

| Service | Default port |
|---|---:|
| SSH | 22 |
| HTTP | 80 |
| HTTPS | 443 |
| MariaDB/MySQL | 3306 |
| PostgreSQL | 5432 |

`mariadb -e "SELECT 1;"` is a lightweight read-only verification query. It avoids
reading or modifying application tables while exercising connection handling,
parsing and result generation.

### Incident reasoning

Distinguish the symptom (the application cannot connect), the affected component
(MariaDB), the diagnostic evidence (failed preparation and directory ownership),
the actionable cause (incorrect ownership), the corrective action, restoration and
preventive configuration. Do not invent the original cause of an ownership change
or claim end-to-end application recovery when only local service verification was
performed.

Related assignment: [Day 09](../linux-devops/day-09/README.md).

## PATH, Executables and Symbolic Links

The shell resolves a command name by searching the directories listed in the
`PATH` environment variable from left to right.

```text
/usr/local/bin:/usr/bin:/bin
```

If an executable's directory is absent from `PATH`, the command cannot be found by
name even though the file exists. An absolute path such as `/usr/local/bin/ansible`
bypasses this search.

| Directory | Purpose |
|---|---|
| `/usr/bin` | Standard system executable directory. |
| `/usr/local/bin` | Locally installed executable programs. |
| `/usr/local/lib` | Locally installed libraries. |
| `~/.local/bin` | User-specific executable directory. |
| `/bin` | Essential executable directory or merged-system alias. |
| `/etc/profile.d` | System-wide shell startup configuration scripts. |
| `site-packages` | Installed Python modules and packages. |

Python modules are imported by the interpreter, while executable scripts are
resolved by the shell. A package installation can therefore place code and command
wrappers in different directories.

`PATH` changes can be temporary for the current shell or persistent through shell
startup files. Changing one user's `.bashrc` does not configure every user, and
profile-based changes may not apply to every non-login shell or execution
environment. Root's login environment can also differ from an ordinary user's
environment.

A symbolic link is a filesystem entry that points to another path. It can make an
existing executable discoverable through a standard directory without duplicating
it.

| Symbolic link | Hard link |
|---|---|
| References another filesystem path. | References the same underlying inode. |
| Can cross filesystems. | Generally cannot cross filesystems. |
| Can become broken if the target disappears. | Can retain access after another filename is removed. |

Replacing links with `ln -sf` can overwrite existing destination entries. Inspect
existing files, package ownership and permissions before creating or forcing links
on production systems.

```text
Package installed
       ↓
Executable available
       ↓
Executable permissions permit access
       ↓
Executable directory discoverable through PATH
       ↓
User can execute command
```

The ability to execute a tool is also separate from the authorisation to perform
remote administrative actions. SSH credentials, remote user permissions, sudo
policy and file permissions still apply.

Related assignments: [Day 08](../linux-devops/day-08/README.md),
[Day 07](../linux-devops/day-07/README.md).
