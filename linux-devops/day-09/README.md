# Day 09 — MariaDB Service Troubleshooting and Recovery

- **Date:** 3 December 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** 100 Days of DevOps
- **Day:** 09
- **Status:** Verified service restoration; end-to-end application recovery not independently tested.

## Business Scenario

The Nautilus application in the Stratos Datacenter experienced a critical database
connectivity incident.

The production support team discovered that the application could not communicate
with its database because the MariaDB service was down on the database server.

The objective was to investigate the service failure, identify the underlying
issue, restore MariaDB and verify its operational state. The work had to preserve
the existing database files and avoid unnecessary changes to the wider server
configuration.

## Task Requirements

- Identify the affected database server.
- Investigate why the MariaDB service is unavailable.
- Resolve the underlying service startup problem.
- Restore MariaDB to a running state.
- Verify database service functionality.
- Review automatic startup configuration to reduce the likelihood of recurrence
  following a reboot.

## Implementation Environment

| Property | Value |
|---|---|
| Management host | `jump-host` |
| Initial user | `thor` |
| Database server | `stdb01` |
| Database server user | `peter` |
| Database software | MariaDB 10.5 |
| Service manager | systemd |
| Service name | `mariadb.service` |
| Database process | `mariadbd` |
| Database directory | `/var/lib/mysql` |
| Database service account | `mysql` |
| Default database TCP port | `3306` |

## Task Interpretation

This assignment was different from the earlier configuration-based exercises. The
task did not ask for a new database, a new user or a changed configuration file.
It described an outage and required a diagnosis.

The practical interpretation was therefore:

1. Reach the database server through the management path.
2. Establish whether the service was installed, running and enabled.
3. Read the available diagnostic information before changing anything.
4. Identify the failed startup stage and the resource involved.
5. Apply the smallest justified corrective change.
6. Restore the service and verify it at several independent layers.
7. Configure automatic startup so that the service is available after a normal
   system boot.

The investigation deliberately avoided reinstalling MariaDB, deleting database
files, recursively changing ownership or weakening permissions. Those actions
would have been broader than the evidence justified.

## Incident Investigation and Implementation

### Step 1 — Connect to the Database Server

```bash
ssh peter@stdb01
```

The database service runs on the database server, not on the jump host. The jump
host is an administrative access point; it does not host the application database
service or its data directory. Diagnosing a service on the jump host would
therefore inspect the wrong operating system.

The connection placed the investigation on `stdb01` using the `peter` account.
The database service itself runs under the dedicated `mysql` service account, so
the administrative account was used only to inspect and repair the service.

### Step 2 — Inspect MariaDB Service Status

```bash
sudo systemctl status mariadb
```

The initial investigation identified:

```text
Loaded: loaded
Active: inactive (dead)
Startup configuration: disabled
```

The software was installed and recognised by systemd, but it was not running.
`Loaded: loaded` means that systemd had found and parsed a service unit for
MariaDB. `Active: inactive (dead)` means that no running service process was
associated with that unit at the time of inspection.

The disabled startup configuration meant that MariaDB was not configured to start
automatically through its normal systemd boot relationship. A disabled unit can
still be started manually, so this finding explained persistence behaviour rather
than the immediate outage.

### Step 3 — Investigate Existing Service Logs

```bash
sudo journalctl -u mariadb -n 50 --no-pager
```

The initial journal inspection returned:

```text
-- No entries --
```

This means that no matching service journal entries were available at that time.
It does not establish the cause of the outage, and it does not prove that the
service had never previously run. Possible explanations include journal
retention, a fresh environment, a unit name mismatch at the time of earlier
events, or an absence of recorded events in the queried scope. None of those
possibilities was independently established, so no single explanation is claimed.

| Component | Purpose |
|---|---|
| `sudo` | Executes with administrative privileges. |
| `journalctl` | Retrieves systemd journal entries. |
| `-u mariadb` | Restricts output to the MariaDB service. |
| `-n 50` | Displays the latest 50 matching entries. |
| `--no-pager` | Prints output directly without opening a pager. |

The absence of useful historical logs made a controlled startup attempt the next
useful diagnostic step.

### Step 4 — Diagnose the Startup Failure

The service was initially started using:

```bash
sudo systemctl start mariadb
```

The startup attempt revealed an underlying service preparation failure.

Detailed service information was inspected using:

```bash
sudo systemctl status mariadb --no-pager
```

The relevant diagnostic findings were:

- The MariaDB socket-check preparation process succeeded.
- The database directory preparation process failed.
- MariaDB could not change ownership of `/var/lib/mysql`.
- Database initialisation failed.
- The systemd service entered a failed state.

The affected preparation component was:

```text
/usr/libexec/mariadb-prepare-db-dir
```

Systemd services can execute preparation commands before launching their main
processes. The MariaDB unit uses such commands to check the socket directory and
prepare the database directory. The service could not proceed successfully
because its database directory preparation failed.

This was a useful diagnostic failure: it narrowed the investigation from a general
"database will not start" symptom to a specific preparation stage and a specific
filesystem path. It was not treated as an unrelated command mistake.

### Step 5 — Inspect Database Directory Ownership

```bash
sudo ls -ld /var/lib/mysql
```

Actual observed ownership and permissions:

```text
drwxr-xr-x root mysql /var/lib/mysql
```

| Component | Meaning |
|---|---|
| `d` | Directory. |
| `rwx` | Owner has read, write and execute permissions. |
| `r-x` | Group has read and execute permissions. |
| `r-x` | Other users have read and execute permissions. |
| `root` | Directory owner. |
| `mysql` | Directory group. |
| `/var/lib/mysql` | MariaDB data directory. |

The directory had permission mode `755`. Because `root` owned the directory, the
`mysql` service account did not have directory write permission through the
ordinary ownership and group permission model. Its access was through the group
class, which granted only read and execute.

This incorrect ownership was identified as the actionable cause of the MariaDB
startup failure. The ownership was not changed by this investigation, and the
original reason it became `root:mysql` was not established. No person or event is
blamed for the original state.

The precise reason the service's own ownership-changing operation initially
failed was also not independently established. The visible evidence supported the
incorrect ownership as the actionable issue, not a complete reconstruction of
every internal failure path.

### Step 6 — Correct Database Directory Ownership

The targeted corrective action was:

```bash
sudo chown mysql:mysql /var/lib/mysql
```

| Component | Purpose |
|---|---|
| `sudo` | Executes with elevated privileges. |
| `chown` | Changes filesystem ownership. |
| First `mysql` | New directory owner. |
| Second `mysql` | New directory group. |
| `/var/lib/mysql` | Target directory. |

The command changed the owner from `root` to `mysql` while retaining the `mysql`
group. The directory permission mode was not changed.

Importantly, the command did not use recursive ownership modification. Targeting
the specific affected directory was preferable because the diagnostic evidence
identified that directory, not the entire database tree, as incorrectly owned.
A recursive change would have altered every file and subdirectory beneath it
without evidence that those entries required modification. Such a change could
mask a narrower problem, take longer on a large data directory and create
unintended ownership changes.

This is an application of minimal remediation and least privilege: change only
what the evidence requires.

### Step 7 — Verify the Ownership Correction

```bash
sudo ls -ld /var/lib/mysql
```

Actual verified result:

```text
drwxr-xr-x mysql mysql /var/lib/mysql
```

| Property | Before | After |
|---|---|---|
| Owner | `root` | `mysql` |
| Group | `mysql` | `mysql` |
| Permission mode | `755` | `755` |
| `mysql` owner's write access | Not available through ordinary permissions | Available through owner permissions |

Changing ownership does not necessarily require changing permission bits. The
permission bits still describe what the owner, group and others may do; ownership
determines which category applies to a particular account. Moving the directory
into the `mysql` account's ownership allowed the existing `rwx` owner bits to
apply to the service account.

### Step 8 — Restore the MariaDB Service

```bash
sudo systemctl start mariadb
```

The startup command completed without displaying an error.

The actual service state was verified:

```bash
sudo systemctl status mariadb --no-pager
```

The observed result confirmed:

```text
Active: active (running)
Status: "Taking your SQL requests now..."
```

Additional observations:

| Component | Result |
|---|---|
| MariaDB socket preparation | `SUCCESS` |
| Database directory preparation | `SUCCESS` |
| Post-start upgrade check | `SUCCESS` |
| Main process | `mariadbd` |
| Main PID | `33004` |
| Tasks | 8 |
| Memory usage at inspection | 68.6 MB |
| Service state | Running |

These process statistics represent observations at the time of verification, not
permanent resource requirements. Task count and memory usage change with
connections and workload.

The successful startup after correcting directory ownership provides strong
evidence that the ownership issue was responsible for preventing service
recovery. It does not prove that no other latent issue exists.

### Step 9 — Verify the Database Network Listener

```bash
sudo ss -tlnp | grep ':3306'
```

Actual observed output:

```text
LISTEN 0 80 *:3306 *:* users:(("mariadbd",pid=33004,fd=19))
```

| Component | Purpose |
|---|---|
| `ss` | Displays socket information. |
| `-t` | Displays TCP sockets. |
| `-l` | Restricts output to listening sockets. |
| `-n` | Displays numerical addresses and ports. |
| `-p` | Displays associated process information where permitted. |
| `grep` | Filters matching output. |
| `:3306` | Identifies the expected database listening port. |

| Field | Meaning |
|---|---|
| `LISTEN` | Socket is listening for connection attempts. |
| `0` | Current receive queue for the listener. |
| `80` | Maximum listening backlog. |
| `*:3306` | Wildcard listening address on TCP port 3306. |
| `*:*` | Unrestricted peer address at the listening socket level. |
| `mariadbd` | Database server process. |
| PID `33004` | Process identifier. |
| `fd 19` | File descriptor associated with the socket. |

The process ID matched the main MariaDB process shown by systemd. This established
that MariaDB itself, rather than another process, was listening on the expected
database port.

A listening wildcard address is not proof of unrestricted remote access. Firewall
rules, routing, security groups, database bind configuration and authentication
still determine whether a remote client can connect. No bind-address or firewall
configuration was modified during this assignment.

### Step 10 — Verify SQL Query Execution

```bash
sudo mariadb -e "SELECT 1;"
```

Actual verified output:

```text
+---+
| 1 |
+---+
| 1 |
+---+
```

| Component | Purpose |
|---|---|
| `sudo` | Runs the client with elevated operating system privileges. |
| `mariadb` | MariaDB command-line client. |
| `-e` | Executes the supplied SQL statement. |
| `SELECT 1;` | Returns a constant value without modifying stored application data. |

This demonstrated that MariaDB could accept a local client connection and process
an SQL query.

It is important to distinguish the layers:

| Layer | What it establishes |
|---|---|
| A running service | systemd has an active main process for the unit. |
| A listening network socket | A process is bound to the expected TCP port. |
| A successful database connection | A client can establish a database session. |
| Successful SQL execution | The server can parse and execute a statement. |
| Full application functionality | The application can authenticate, reach its database and perform its business operations. |

The query does not independently verify existing application databases,
application credentials or remote application connectivity.

### Step 11 — Enable Automatic Service Startup

The service was running but remained disabled.

Automatic startup was configured using:

```bash
sudo systemctl enable mariadb
```

The operation created the following symbolic links:

```text
/etc/systemd/system/mysql.service
    → /usr/lib/systemd/system/mariadb.service

/etc/systemd/system/mysqld.service
    → /usr/lib/systemd/system/mariadb.service

/etc/systemd/system/multi-user.target.wants/mariadb.service
    → /usr/lib/systemd/system/mariadb.service
```

The `mysql.service` and `mysqld.service` entries provide service aliases. They
allow administrators and software that use the older MySQL service names to reach
the same MariaDB unit.

The `multi-user.target.wants` relationship enables MariaDB during normal
multi-user system startup. When the system reaches that target, systemd starts the
linked unit.

Enabling the service does not require restarting the currently running process.
Enablement changes boot-time relationships; it does not replace the active
process.

These symbolic links use the same filesystem concept encountered during the
previous Ansible installation assignment, where links exposed executables through
a standard directory. In this case, the links are systemd relationships rather
than command-discovery links, but the underlying idea of a path pointing to
another path is the same.

### Step 12 — Verify Automatic Startup Configuration

```bash
sudo systemctl is-enabled mariadb
```

Actual user-confirmed result:

```text
enabled
```

No server reboot was performed. Therefore, the automatic startup configuration
was verified, but actual post-reboot service behaviour was not tested. A future
reboot should be followed by service and listener checks before the configuration
is treated as fully proven in operation.

## Root Cause and Incident Resolution Summary

| Incident component | Finding |
|---|---|
| Initial symptom | Nautilus application unable to connect to database |
| Affected component | MariaDB 10.5 on `stdb01` |
| Initial service state | Inactive |
| Startup problem | Database directory preparation failure |
| Identified configuration issue | Incorrect ownership of `/var/lib/mysql` |
| Original directory ownership | `root:mysql` |
| Corrected ownership | `mysql:mysql` |
| Corrective action | Targeted directory ownership modification |
| Service restoration | Successful |
| Network listener | TCP 3306 listening |
| Local SQL query | Successful |
| Preventive configuration | Automatic startup enabled |
| Remote application connectivity | Not independently tested |

Troubleshooting flow:

```text
Application database connectivity incident
                  ↓
Inspect MariaDB service
                  ↓
Investigate startup failure
                  ↓
Identify database directory preparation issue
                  ↓
Inspect directory ownership
                  ↓
Correct root:mysql to mysql:mysql
                  ↓
Restore MariaDB service
                  ↓
Verify running process
                  ↓
Verify TCP listener
                  ↓
Execute local SQL query
                  ↓
Enable automatic startup
```

## Technical Knowledge Acquired

### 1. Database Fundamentals

| Concept | Meaning |
|---|---|
| Database | Organised collection of persistent information. |
| DBMS | Software that manages stored information. |
| RDBMS | Relational database management system. |
| MariaDB | Relational database management software. |
| SQL | Structured Query Language. |
| Database server | Machine hosting the database service. |
| Database client | Application or utility communicating with the database. |

Applications use databases to store information that must survive process
restarts, application deployments and ordinary reboots. A banking application,
for example, records account balances, transactions and customer details in a
database. The application reads and writes that information through the database
service rather than keeping authoritative records only in memory.

The database server provides the service and manages storage. The client sends
requests and receives results. The DBMS manages concurrency, integrity,
authentication and persistent storage on behalf of clients.

### 2. Application and Database Architecture

```text
User / Web browser
        ↓
Application server
        ↓
Database connection
        ↓
MariaDB server
        ↓
Persistent database files
```

The application and database can operate on separate servers. The application
contains business logic, whereas MariaDB processes database requests. Separating
them allows each tier to be scaled, maintained and secured independently, but it
also introduces a network dependency between the tiers.

A failure in the database tier can therefore appear as an application failure.
The incident response must establish which tier is actually unhealthy rather than
assuming that the application code is at fault.

### 3. Database Connection Parameters

| Parameter | Purpose |
|---|---|
| Host | Database server location. |
| Port | Database network endpoint. |
| Username | Authentication identity. |
| Password | Authentication credential. |
| Database name | Requested logical database. |

Illustrative values only:

```text
Host: db.example.internal
Port: 3306
Username: app_user
Database: appdb
```

Actual application credentials and database names are not reproduced. Connection
parameters must match the server's configuration and the application's
authorisation.

### 4. MariaDB Service and Daemons

A daemon is a background process that provides a service without an interactive
terminal. Linux services are commonly managed by systemd, which starts, stops,
supervises and reports on their processes.

| Service | Responsibility |
|---|---|
| `sshd` | SSH access. |
| `crond` | Scheduled task execution. |
| `httpd` | HTTP web serving. |
| `mariadbd` | Database request processing. |

Stopping a database service does not necessarily delete its stored data. The
process and the persistent data are separate components. This is why restoring
the service after correcting directory ownership preserved the existing database
files.

### 5. Common Causes of Database Service Failure

General possible causes include:

- Incorrect filesystem ownership.
- Incorrect permissions.
- Configuration errors.
- Insufficient disk space.
- Memory exhaustion.
- Port conflicts.
- Filesystem restrictions.
- Database file corruption.
- Missing dependencies.
- Disabled automatic startup.

In this incident, the evidence identified incorrect ownership of the database
directory as the actionable cause. The other possibilities are general
troubleshooting knowledge and were not all independently excluded. A professional
investigation distinguishes the identified cause from the wider list of
possibilities.

### 6. Linux Service Management with systemd

| Operation | Purpose |
|---|---|
| `start` | Starts a service immediately. |
| `stop` | Stops a service. |
| `restart` | Stops and starts a service. |
| `status` | Displays service state and recent information. |
| `enable` | Configures startup relationships. |
| `disable` | Removes normal automatic startup relationships. |
| `is-active` | Checks current activity. |
| `is-enabled` | Checks enablement state. |

A service can be running but disabled, or enabled but inactive. Runtime state and
startup configuration are separate dimensions. The MariaDB service was initially
inactive and disabled; after recovery it was active and enabled.

### 7. Service States

- **Active** — the unit has a running main process.
- **Inactive** — the unit is not running.
- **Failed** — the unit attempted an operation and failed, or exited abnormally.
- **Activating** — the unit is in the process of starting.
- **Deactivating** — the unit is in the process of stopping.
- **Loaded** — systemd found and parsed the unit configuration.
- **Enabled** — startup relationships are configured for boot.
- **Disabled** — normal automatic startup relationships are absent.
- **Preset** — a distribution policy determines whether a unit is enabled or
  disabled by default.

Runtime service state and startup configuration answer different questions. A
service can be healthy now but absent after the next boot if it is not enabled.

### 8. systemd Service Preparation Stages

| Directive | Responsibility |
|---|---|
| `ExecStartPre` | Runs preparation commands before the main service. |
| `ExecStart` | Launches the main service process. |
| `ExecStartPost` | Performs additional startup-related operations. |
| `MainPID` | Identifies the main service process. |

The MariaDB unit used preparation commands for socket checking, database directory
preparation and a post-start upgrade check. When a preparation command fails,
systemd can prevent the main database process from starting. This is why the
ownership problem surfaced as a service startup failure rather than as a simple
database client error.

### 9. Exit Codes

An exit status of zero normally indicates successful command execution. A
non-zero exit status generally indicates failure or another application-defined
condition.

The MariaDB preparation process initially exited unsuccessfully, which caused the
unit to fail. After the ownership correction, the same preparation stage completed
successfully and the service started. The exit status is a signal to the service
manager; it is not necessarily a complete explanation of the underlying cause.

### 10. Logging and journalctl

The systemd journal stores structured log information for system services. Useful
inspection patterns include:

- Filtering by unit with `-u`.
- Limiting output with `-n`.
- Disabling the pager with `--no-pager`.
- Reading timestamps to establish sequence.
- Looking for error messages and the stage at which they occur.

Logs are valuable before making infrastructure modifications because they can
distinguish a symptom from a cause. In this incident, the initial journal had no
entries, so systemd's service status provided the useful preparation-stage
evidence.

### 11. Linux File Ownership

- **User ownership** identifies the account that owns a file or directory.
- **Group ownership** identifies a group associated with it.
- **Service accounts** are dedicated identities for services; MariaDB uses
  `mysql`.
- **Filesystem permission evaluation** applies owner, group or other permission
  categories depending on the accessing identity.
- Services should normally run under dedicated accounts rather than `root` so that
  their privileges are limited.

`root:mysql` means the owner is `root` and the group is `mysql`. `mysql:mysql`
means both owner and group are `mysql`. The change allowed the service account to
use the owner permission category.

### 12. Directory Permissions

| Permission | Meaning for directories |
|---|---|
| Read | List directory entries. |
| Write | Create, remove or rename entries, subject to other required permissions. |
| Execute | Traverse the directory and access entries where permitted. |

Octal mode `755` corresponds to:

```text
rwx r-x r-x
```

The `mysql` user could not normally create database files when it was only
associated with the directory's read-and-execute group permissions. Directory
write permission is required to create or remove entries within the directory.

### 13. chown vs chmod

| Command | Responsibility |
|---|---|
| `chown` | Changes file or directory ownership. |
| `chmod` | Changes filesystem permission bits. |
| `chgrp` | Changes group ownership. |

`chown` was the appropriate corrective operation because the directory had the
correct permission mode but the wrong owner. Changing permissions to `777` would
have been an unnecessarily broad and insecure workaround: it would have granted
write access to every local account instead of assigning the directory to the
service account that needed it.

### 14. Targeted vs Recursive Changes

```bash
sudo chown mysql:mysql /var/lib/mysql
```

targets only the specified directory. A recursive form such as `chown -R` would
affect underlying files and subdirectories as well.

Recursive changes can be appropriate when evidence shows that a whole tree has
the wrong ownership, such as after restoring data from an archive with incorrect
metadata. They should not be used as a default remedy. Minimal remediation and
least privilege favour the smallest change that resolves the verified problem.

### 15. Network Ports and Sockets

An IP address identifies a network interface. A TCP port identifies a service
endpoint on that interface. A listening socket waits for connection attempts, and
an established connection represents an active conversation.

The building analogy is useful: the IP address is the building address and the
port is the door or office number. Reaching the building does not prove that the
correct office is open.

| Service | Default port |
|---|---:|
| SSH | 22 |
| HTTP | 80 |
| HTTPS | 443 |
| MariaDB/MySQL | 3306 |
| PostgreSQL | 5432 |

A file descriptor is a process-level handle for an open resource such as a socket.
The `ss` output associated file descriptor 19 with the MariaDB listening socket.

### 16. ss vs netstat

Both tools can inspect network socket information. `ss` is the modern Linux
socket inspection utility and is generally preferred on current systems.

Checking which process owns a listening socket is more informative than checking
only whether a port number appears. A different process could be bound to port
3306, which would not prove that MariaDB was serving requests. The `ss -p` output
identified `mariadbd` and its process ID.

### 17. Bind Addresses

| Address | Meaning |
|---|---|
| `127.0.0.1` | IPv4 loopback interface. |
| `0.0.0.0` | All available IPv4 interfaces. |
| Specific private IP | Selected interface address. |
| `::` | IPv6 wildcard address. |
| `*` | Wildcard representation that depends on the displayed socket. |

Listening on all interfaces does not automatically permit unrestricted remote
access. Network routing, firewall policies, authentication and authorisation
remain relevant. No bind-address configuration was modified during this
assignment.

### 18. SQL Fundamentals

SQL is the language used to define, query and manipulate relational data. MariaDB
accepts SQL statements from clients and returns results.

- `SELECT` retrieves data.
- A database query is a request for information or an operation.
- Read-only verification avoids modifying stored data.
- A database connection establishes a session.
- Authentication proves the client identity.
- Authorisation determines which operations that identity may perform.

`SELECT 1;` is useful as a lightweight database-engine verification query because
it exercises connection handling, statement parsing and result generation without
reading or modifying application tables.

### 19. Database Connectivity Troubleshooting Layers

| Layer | Verification question |
|---|---|
| Service | Is MariaDB active? |
| Process | Is `mariadbd` operational? |
| Network listener | Is MariaDB listening on its expected port? |
| Network reachability | Can the application server reach the database server? |
| Authentication | Can the application identity establish a database session? |
| Authorisation | Does that identity have required database permissions? |
| Application | Can the application successfully perform its intended database operations? |

Validating one layer does not automatically prove the next layer is working. A
running service can fail to listen; a listening socket can reject authentication;
an authenticated session can lack table permissions; and a permitted query can
still fail to satisfy the application's business logic.

### 20. Remote Connectivity Verification

The assignment was verified locally. A supplementary technique, not executed
during this assignment, would be:

```bash
nc -zv stdb01 3306
```

This would test TCP reachability when executed from an appropriate application
server with Netcat installed. A successful TCP connection does not prove database
authentication or SQL functionality. Full application verification requires
testing the existing application with its legitimate database configuration.

### 21. Avoid Unnecessary Security Changes

No firewall changes, database privilege changes, password resets or bind-address
modifications were performed. Making such changes without evidence could:

- Increase database exposure.
- Introduce new security risks.
- Cause application configuration inconsistencies.
- Make incident diagnosis more difficult.
- Violate least privilege principles.

Unnecessary changes also expand the set of variables that must be considered if
the problem recurs.

### 22. Automatic Startup and systemd Symbolic Links

- **Service unit files** describe how systemd manages a service.
- **Service aliases** provide alternative names for the same unit.
- **Symbolic links** connect filesystem paths or systemd relationships.
- **Systemd targets** group units for a particular system state.
- **`multi-user.target`** represents normal multi-user operation.
- **Startup dependencies** determine which units start for a target.
- **Service enablement** creates the relationships that cause a unit to start at
  boot.

This relates to the earlier cron assignment, where service start and enablement
were treated as separate operations, and to the Ansible assignment, where symbolic
links made executables discoverable.

### 23. Production Incident Management

| Incident element | Meaning |
|---|---|
| Incident symptom | What users or monitoring observed. |
| Affected component | The system or service that failed. |
| Diagnostic evidence | Output that narrows the investigation. |
| Root cause identification | The actionable cause supported by evidence. |
| Corrective action | The change that resolves the cause. |
| Service restoration | Returning the service to operation. |
| Preventive action | Reducing the chance of recurrence. |
| Verification | Confirming the restored state. |
| Incident documentation | Recording findings and remaining uncertainty. |

The reason the directory ownership originally changed was not established. No
incident timeline or responsible person is invented here. The documentation
records the observed state, the action taken and the verified result.

### 24. Minimal Remediation

Minimal remediation means applying the smallest justified change needed to resolve
a problem. The corrective action changed only the affected directory ownership.

It did not involve:

- Reinstalling MariaDB.
- Deleting database files.
- Recursively changing ownership.
- Disabling security controls.
- Granting excessive permissions.
- Opening firewall ports unnecessarily.

This approach limits unintended consequences and keeps the relationship between
the change and the observed outcome clear.

### 25. Service Restoration vs Full Incident Resolution

The MariaDB service was restored and locally verified. However, full end-to-end
application recovery was not independently demonstrated.

This distinction is important in production incident reporting. A database
service can be running, listening and accepting local queries while the
application still fails because of credentials, network policy, database
authorisation, application configuration or a separate dependency. The incident
should be described as service restoration with local verification, not as proven
application recovery.

## Verification Summary

| Requirement | Result |
|---|---|
| Correct database server | Confirmed |
| MariaDB version | 10.5 |
| Service startup issue diagnosed | Confirmed |
| Incorrect directory ownership identified | Confirmed |
| Ownership corrected | Confirmed |
| MariaDB service running | Confirmed |
| Database preparation process | Successful |
| TCP port 3306 | Listening |
| Local SQL execution | Successful |
| Automatic startup | Enabled |
| Post-reboot behaviour | Not tested |
| Existing application database contents | Not independently inspected |
| Remote application connectivity | Not independently tested |
| Official KodeKloud assessment | Not independently captured |

## Key Takeaways

- A failed service is a symptom; preparation-stage output can reveal the
  underlying resource problem.
- A disabled service can still be started manually; enablement controls boot-time
  behaviour.
- Directory ownership and permission bits are separate controls.
- The owner permission class applies to the owning account, so changing ownership
  can restore write access without changing mode `755`.
- A targeted `chown` is safer than a recursive change when only one directory is
  implicated.
- A listening socket should be attributed to the expected process, not merely to
  a port number.
- Local SQL success proves engine operation but not full application connectivity.
- Enabling a service does not restart it, and no reboot was performed to prove
  post-boot behaviour.
- Minimal remediation preserves data and limits unintended security changes.

## Skills Acquired

- Linux production incident troubleshooting.
- MariaDB service administration.
- Systemd service management.
- Service log analysis.
- Root cause investigation.
- Filesystem ownership management.
- Linux permission interpretation.
- Service preparation troubleshooting.
- Network socket inspection.
- TCP listener verification.
- SQL query verification.
- Automatic service startup configuration.
- Minimal remediation.
- Technical incident documentation.

## Potential CV Achievement

Diagnosed and resolved a MariaDB service startup failure in a simulated production
environment by analysing systemd diagnostics, correcting database directory
ownership, restoring the service and validating TCP listeners, local SQL execution
and automatic startup configuration.

## Related References

- [Linux Administration Fundamentals](../../resources/linux-administration-fundamentals.md)
- [Linux Command Reference](../../resources/linux-command-reference.md)
- [Networking Fundamentals](../../resources/networking-fundamentals.md)
- [Linux Day 06 — Cron Job Scheduling Across Application Servers](../day-06/README.md)
- [Linux Day 07 — Passwordless SSH Authentication from a Jump Host](../day-07/README.md)
- [Linux Day 08 — System-Wide Ansible Installation](../day-08/README.md)
- [Linux and System Administration Track](../README.md)
- [Main Portfolio README](../../README.md)
- [MariaDB documentation](https://mariadb.com/docs/)
- [systemctl manual](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html)
- [systemd.service manual](https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html)
- [journalctl manual](https://www.freedesktop.org/software/systemd/man/latest/journalctl.html)
- [GNU Coreutils manual](https://www.gnu.org/software/coreutils/manual/)
- [ss manual](https://man7.org/linux/man-pages/man8/ss.8.html)
