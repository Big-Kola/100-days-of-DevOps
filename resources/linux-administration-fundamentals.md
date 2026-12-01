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

Related assignments: [Day 06](../linux-devops/day-06/README.md).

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
[Day 06](../linux-devops/day-06/README.md).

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
