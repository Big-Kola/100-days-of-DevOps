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

Related assignments: [Day 03](../linux-devops/day-03/README.md).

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
[Day 04](../linux-devops/day-04/README.md).
