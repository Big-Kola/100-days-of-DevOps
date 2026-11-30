# Day 06 — Cron Job Scheduling Across Application Servers

- **Date:** 29 November 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** 100 Days of DevOps
- **Day:** 06

## Business Scenario

The Nautilus system administration team has prepared scripts to automate
recurring operational tasks across application servers in the Stratos Datacenter.

Before deploying the actual automation scripts, the team requires a
proof-of-concept test to confirm that scheduled command execution works correctly
across all application servers.

The test must demonstrate that a command can be scheduled, that the scheduling
daemon is running, and that the command actually executes at the configured time.

## Task Requirements

1. Install the `cronie` package on all three application servers.
2. Start the `crond` service.
3. Configure the following cron job for the root user on each server:

```cron
*/5 * * * * echo hello > /tmp/cron_text
```

The assignment does not require deploying the real automation scripts, creating
system-wide cron entries, or changing the existing schedule of any other user.

## Infrastructure Environment

| Server | Hostname | SSH user |
|---|---|---|
| Application Server 1 | stapp01 | tony |
| Application Server 2 | stapp02 | steve |
| Application Server 3 | stapp03 | banner |

The servers use an Enterprise Linux 9-compatible package environment, as
demonstrated by the installed RPM package versions.

## Task Interpretation

Each application server is an independent operating system instance. It has its
own package database, systemd service manager, cron spool and filesystem.

Installing `cronie` or editing root's crontab on one server therefore does not
change any other server. The same configuration must be applied separately to
each host.

The jump host is an access path, not a configuration management system. Connecting
through it does not distribute packages or schedules to the target servers.

The selected approach was:

1. Install the cron implementation on each server.
2. Start and enable the scheduling daemon on each server.
3. Add the required entry to root's personal crontab on each server.
4. Verify the package, service state, crontab contents and generated output.

Root's personal crontab was chosen because the ticket explicitly requires the job
for the root user. A system-wide crontab would also be valid in general, but it
would introduce a different management model and a required username field.

## Implementation

### Step 1 — Connect to the Application Servers

Each server was accessed independently from the jump host.

```bash
ssh tony@stapp01
```

```bash
ssh steve@stapp02
```

```bash
ssh banner@stapp03
```

The installation and configuration had to be performed independently on each
server because the hosts do not share:

- A package database.
- A running `crond` process.
- A systemd unit state.
- A root crontab.
- A local `/tmp` filesystem.

The hostnames resolve to separate application servers. A change applied to
`stapp01` remains local to `stapp01` unless a separate automation tool is used to
distribute it.

This repetition is a normal characteristic of manual multi-server administration
and is the reason configuration management tools are valuable at scale.

### Step 2 — Check Cronie Installation

```bash
rpm -q cronie
```

The `rpm` command queries the local RPM package database.

| Component | Purpose |
|---|---|
| `rpm` | RPM package management utility. |
| `-q` | Query mode. |
| `cronie` | Name of the package being queried. |

RPM records installed package metadata in its local database. A successful query
returns the package name, version, release and architecture, for example:

```text
cronie-1.5.7-16.el9.x86_64
```

If the package is not installed, the query does not return a package record. The
command is therefore useful both before installation, to establish the current
state, and afterwards, to confirm the result.

### Step 3 — Install Cronie

The installation method discovered through independent research was:

```bash
sudo yum install cronie
```

The recommended native package manager command for Enterprise Linux 9-based
systems was:

```bash
sudo dnf install -y cronie
```

On modern Enterprise Linux distributions, `yum` provides compatibility with DNF
functionality. The `yum` command is commonly retained as a familiar interface
while the underlying package management work is performed by DNF.

| Component | Purpose |
|---|---|
| `sudo` | Executes the installation with administrative privileges. |
| `yum` / `dnf` | Package manager used to resolve and install software. |
| `install` | Requests package installation. |
| `-y` | Answers yes to the confirmation prompt automatically. |
| `cronie` | Package that provides the cron scheduling implementation. |

The terminal record preserved the installation result rather than a complete
command transcript. I therefore do not claim that a specific installation
invocation was captured on every server.

The installation output confirmed the presence of the following packages:

```text
cronie-1.5.7-16.el9.x86_64
cronie-anacron-1.5.7-16.el9.x86_64
crontabs-1.11-26.20190603git.el9.noarch
```

| Package | Role |
|---|---|
| `cronie` | Provides the `crond` daemon and the `crontab` utility. |
| `cronie-anacron` | Provides anacron support for periodic jobs that may have been missed. |
| `crontabs` | Provides cron directory structure and related cron configuration files. |

The package manager installed these dependencies automatically. Dependency
resolution means that the administrator requests the main package, while the
package manager determines and installs the additional packages required for it
to function correctly.

The `el9` component in the package names indicates that the packages were built
for an Enterprise Linux 9-compatible distribution. The `x86_64` component
indicates the 64-bit x86 architecture. The `noarch` package contains
architecture-independent content.

### Step 4 — Start the Cron Daemon

```bash
sudo systemctl start crond.service
```

This activates the scheduling service immediately.

| Component | Purpose |
|---|---|
| `sudo` | Executes the service operation with administrative privileges. |
| `systemctl` | Controls systemd units and services. |
| `start` | Starts the service now. |
| `crond.service` | The cron daemon unit. |

Starting a service does not, by itself, configure it to start automatically during
future system boots.

### Step 5 — Enable Automatic Startup

```bash
sudo systemctl enable crond.service
```

This configures the service to start automatically during system boot.

Enabling was an additional operational measure beyond the explicit requirement to
start the service. It improves resilience because scheduled tasks would otherwise
stop running after a reboot until the service was started again manually.

The installation output also showed the creation of a systemd service symlink.

Systemd uses symbolic links to record which units should be started for a
particular target. A typical enabled service symlink has the following form:

```text
/etc/systemd/system/multi-user.target.wants/crond.service
    -> /usr/lib/systemd/system/crond.service
```

The symlink is the persistent declaration. When the system reaches the relevant
target during boot, systemd follows the enabled unit links and starts the
services.

| State | Meaning |
|---|---|
| Started | The service is running now. |
| Enabled | The service is configured to start automatically at boot. |

A supplementary equivalent command is:

```bash
sudo systemctl enable --now crond.service
```

This alternative combines enabling and immediate starting in one operation. It is
documented as a reference technique rather than as a claim that it was used on
every server.

### Step 6 — Verify Package Installation

```bash
rpm -q cronie
```

Verified output on App Servers 1 and 2:

```text
cronie-1.5.7-16.el9.x86_64
```

The query confirms that the RPM database records the package as installed and
reports its exact version, release and architecture.

### Step 7 — Verify Service Status

```bash
systemctl is-active crond
```

Verified output:

```text
active
```

```bash
systemctl is-enabled crond
```

Verified output:

```text
enabled
```

`is-active` checks the current runtime state. `is-enabled` checks the persistent
startup configuration. The two checks answer different questions and should
normally be performed together when validating a service.

### Step 8 — Configure Root's Crontab

Open root's personal crontab:

```bash
sudo crontab -e
```

An alternative command that explicitly selects the Vi editor is:

```bash
sudo EDITOR=vi crontab -e
```

The following entry was added:

```cron
*/5 * * * * echo hello > /tmp/cron_text
```

For Vi or Vim:

1. Press `i` to enter insert mode.
2. Enter the cron job.
3. Press `Esc`.
4. Type `:wq`.
5. Press Enter.

Any existing entries in the crontab should be preserved. Editing a crontab is not
an instruction to replace unrelated schedules.

The successful installation message was:

```text
crontab: installing new crontab
```

The `crontab -e` command opens a temporary copy of the current user's crontab,
starts the configured editor, validates the saved content and installs it into the
user's cron spool. The successful installation message confirms that the edited
schedule was accepted.

No additional service restart is required after changing a crontab. The cron
daemon reads the user's schedule from the spool; the schedule is not embedded in
the daemon's own configuration file.

### Step 9 — Verify Root's Crontab

```bash
sudo crontab -l
```

Verified output on App Server 2:

```cron
*/5 * * * * echo hello > /tmp/cron_text
```

The `-l` option lists the current user's crontab. Because the command was run with
`sudo`, the listed schedule belongs to root under the normal sudo configuration.

### Step 10 — Verify Automatic Execution

```bash
cat /tmp/cron_text
```

Actual verified output on App Server 2:

```text
hello
```

This confirms that the scheduled command successfully generated the required file.

The command in the crontab redirects the output of `echo hello` into
`/tmp/cron_text`. The presence of the file with the expected content demonstrates
that the job ran and that the shell performing the job had permission to create
the file.

The workflow was reported as completed across all three application servers.
Separate terminal evidence of automatic file creation was captured on App Server
2; equivalent output on the other two servers was not independently recorded in
the supplied material.

### Step 11 — Inspect System Time and Service Logs

The following diagnostic commands were executed on App Server 2:

```bash
date
```

```bash
sudo journalctl -u crond --no-pager -n 30
```

```bash
systemctl is-active crond
```

These commands support operational verification.

`date` displays the server's current date, time and timezone. Cron scheduling is
based on the system clock and timezone, so confirming the clock is an important
part of diagnosing unexpected execution times.

`journalctl -u crond` displays log entries associated with the cron daemon. The
options are explained in detail in the technical knowledge section below.

`systemctl is-active crond` confirms that the daemon is currently running. A
schedule cannot execute if the daemon is inactive.

These commands represent operational verification and diagnostic knowledge that
can be reused when troubleshooting scheduled tasks.

## Technical Knowledge Acquired

### 1. Automation and Task Scheduling

Organisations automate repetitive administrative activities because manual
execution is time-consuming, inconsistent and easy to forget.

Typical scheduled tasks include:

- Data backups.
- Application health checks.
- Log processing.
- System reporting.
- Temporary file cleanup.
- Infrastructure maintenance.

| Benefit | Explanation |
|---|---|
| Consistency | The same command runs in the same way at the planned time. |
| Reduced manual intervention | Administrators do not need to remember routine work. |
| Reliability | Schedules continue during quiet periods and outside office hours. |
| Auditability | The schedule itself documents what should happen and when. |
| Scalability | A defined process can be replicated across many servers. |

Automation does not remove the need for monitoring. A scheduled job can fail
silently if its output is not checked, its environment is incomplete or its
dependencies are unavailable.

### 2. Cron, Cronie, Crond, Crontab and Cron Job

| Term | Meaning |
|---|---|
| Cron | Linux scheduling mechanism |
| Cronie | Software package implementing Cron functionality |
| Crond | Background scheduling daemon |
| Crontab | Schedule containing commands and execution times, and the utility used to manage it |
| Cron job | Individual scheduled command or task |
| Anacron | Scheduling utility designed to execute certain periodic jobs that may have been missed while a system was unavailable |

Memory aid:

Cronie provides the software, crond runs the scheduler, crontab contains the
schedule, and a cron job is an individual scheduled task.

The distinction matters during troubleshooting. Installing the package does not
start the daemon. Starting the daemon does not create a schedule. Creating a
schedule does not guarantee that the command itself will succeed.

### 3. Linux Daemons

A daemon is a background process that provides system functionality without
requiring continuous user interaction.

| Daemon | Responsibility |
|---|---|
| `sshd` | SSH connections |
| `crond` | Scheduled task execution |
| `httpd` | Apache web services |
| `dockerd` | Docker container management |
| `systemd` | System and service management |

Software installation does not necessarily mean its associated service is
running. A package may install unit files and binaries without starting the
service, and a service may be disabled even when its files are present.

The administrator must therefore verify both installation and runtime state.

### 4. Cron Expression Structure

A standard user crontab contains five scheduling fields followed by a command.

```text
Minute Hour Day-of-month Month Day-of-week Command
```

| Field | Valid range |
|---|---|
| Minute | 0–59 |
| Hour | 0–23 |
| Day of month | 1–31 |
| Month | 1–12 |
| Day of week | 0–7 |

Sunday can be represented by either `0` or `7`.

| Operator | Meaning |
|---|---|
| `*` | Every permitted value |
| `/` | Step interval |
| `,` | List of specific values |
| `-` | Range of values |

Examples of operator combinations:

```cron
0,30 * * * *        # At minutes 0 and 30 of every hour
0 9-17 * * 1-5      # Every hour from 09:00 to 17:00 on weekdays
*/15 8-18 * * *     # Every 15 minutes between 08:00 and 18:59
```

### 5. Practical Cron Expressions

| Expression | Schedule |
|---|---|
| `* * * * *` | Every minute |
| `*/5 * * * *` | Every five minutes |
| `*/10 * * * *` | Every ten minutes |
| `*/30 * * * *` | Every thirty minutes |
| `0 * * * *` | At the beginning of every hour |
| `0 6 * * *` | Every day at 6 AM |
| `30 8 * * *` | Every day at 8:30 AM |
| `0 0 * * *` | Every midnight |
| `0 9 * * 1` | Every Monday at 9 AM |
| `0 9 * * 1-5` | Every weekday at 9 AM |
| `0 0 1 * *` | First day of every month at midnight |
| `0 0 1 1 *` | January 1 every year at midnight |

Traditional Cron generally treats restricted day-of-month and day-of-week fields
using OR matching when both are restricted. For example, a schedule that specifies
both a day of the month and a day of the week may run when either condition
matches. This is a common source of unexpected schedules and should be checked
against the behaviour of the specific cron implementation.

### 6. Understanding the Five-Minute Schedule

The assignment expression was:

```cron
*/5 * * * * echo hello > /tmp/cron_text
```

This executes at clock minutes divisible by five:

```text
00, 05, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55
```

Under uninterrupted normal operation:

```text
Executions per hour = 60 ÷ 5 = 12
Executions per 24-hour day = 12 × 24 = 288
```

Cron follows the configured clock schedule rather than starting a five-minute
countdown when the job is installed.

Illustrative example:

| Job installed at | Next scheduled execution |
|---|---|
| 22:41 | 22:45 |
| 22:43 | 22:45 |
| 22:44 | 22:45 |
| 22:46 | 22:50 |

The server timezone is relevant because the schedule is interpreted against the
server's local clock. Two servers in different timezones would execute the same
crontab at different absolute times. Checking the server's clock with `date` is
therefore part of routine verification.

### 7. Linux Standard Output and Redirection

```bash
echo hello
```

This sends the text to standard output.

```bash
echo hello > /tmp/cron_text
```

This redirects the output into a file.

The shell creates the file if it does not exist and sufficient permissions are
available.

| Operator | Behaviour |
|---|---|
| `>` | Creates or truncates a file before writing output |
| `>>` | Creates a file or appends output to existing contents |

If today's job executes repeatedly, the file normally continues to contain one
line:

```text
hello
```

Each execution truncates the file and writes the new output. Using append
redirection instead would accumulate additional lines.

Linux programs normally use three standard streams:

| Stream | File descriptor | Purpose |
|---|---|---|
| Standard input | `0` | Data read by the program |
| Standard output | `1` | Normal program output |
| Standard error | `2` | Error and diagnostic output |

Redirection operators can target these streams. For example:

```bash
command > /tmp/output.txt 2> /tmp/error.txt
```

This sends normal output and error output to separate files.

A cron job's output is not normally displayed in an interactive terminal. If the
job produces output that is not redirected, cron may attempt to send it by mail,
depending on the system configuration. Production jobs should therefore define
where output and errors are recorded.

### 8. Root Crontab vs User Crontab

Each Linux user can have an independent crontab.

Commands scheduled through root's personal crontab execute with root privileges.

| Command | Purpose |
|---|---|
| `crontab -e` | Edit the current user's crontab |
| `crontab -l` | List the current user's scheduled jobs |
| `sudo crontab -e` | Edit root's crontab under normal sudo configuration |
| `sudo crontab -l` | List root's crontab |
| `sudo crontab -u tony -e` | Edit Tony's crontab |
| `crontab -r` | Remove the current user's entire crontab |

The `crontab -r` command must be used cautiously because it removes the entire
crontab rather than a single entry. An administrator intending to remove one job
should edit the crontab and delete only the relevant line.

Root's crontab should not be used for convenience when an ordinary service account
would suffice. Running scheduled work as root increases the impact of a mistake or
compromise.

### 9. Personal Crontab vs System-Wide Crontab

Personal crontab syntax:

```cron
*/5 * * * * echo hello > /tmp/cron_text
```

System-wide crontab syntax:

```cron
*/5 * * * * root echo hello > /tmp/cron_text
```

| Feature | Personal crontab | System-wide crontab |
|---|---|---|
| Management | crontab utility | `/etc/crontab` or `/etc/cron.d/` |
| Scheduling fields | Five | Five |
| Username field | Not required | Required |
| Execution identity | Determined by crontab owner | Explicitly specified |

Both are valid scheduling approaches, but root's personal crontab was selected
because it directly satisfies the engineering ticket.

Configuring both methods for the same job would create duplicate executions and
should be avoided.

### 10. Service Management with Systemd

| Command | Purpose |
|---|---|
| `systemctl start` | Start the service immediately |
| `systemctl enable` | Configure automatic startup |
| `systemctl stop` | Stop a running service |
| `systemctl disable` | Remove automatic startup configuration |
| `systemctl restart` | Restart the service |
| `systemctl status` | Display detailed service status |
| `systemctl is-active` | Check runtime activity |
| `systemctl is-enabled` | Check automatic startup configuration |
| `systemctl enable --now` | Enable and immediately start |

Active and enabled represent different aspects of service configuration. A service
can be active but not enabled, enabled but not currently active, or both.

This mirrors the runtime-versus-persistent distinction encountered in SELinux
administration: a runtime change takes effect immediately, while a persistent
change survives reboot. The same principle applies to many systemd operations.

### 11. Journalctl and Operational Verification

```bash
sudo journalctl -u crond --no-pager -n 30
```

| Component | Meaning |
|---|---|
| `journalctl` | Queries systemd journal logs |
| `-u crond` | Filters by the crond unit |
| `--no-pager` | Displays results directly |
| `-n 30` | Shows the latest 30 matching entries |

The command is useful for confirming that the daemon started, that jobs were
launched and whether the service reported errors.

Additional reference commands:

```bash
stat /tmp/cron_text
```

```bash
ls -l /tmp/cron_text
```

Modification timestamps and file ownership can help verify scheduled execution.
For example, a modification time that matches a five-minute boundary is consistent
with the configured schedule. These supplementary commands were not confirmed as
executed during the assignment.

### 12. Production Cron Best Practices

- Use absolute paths where appropriate.
- Account for Cron's limited environment and `PATH`.
- Use dedicated service accounts where possible.
- Apply least privilege.
- Protect scripts against unauthorised modification.
- Review logs and execution results.
- Prevent overlapping executions where necessary.
- Consider error handling.
- Use appropriate log rotation.
- Avoid unnecessary root execution.
- Preserve existing scheduled tasks.
- Avoid predictable privileged output files in world-writable directories in
  production where safer alternatives are available.

Cron jobs often run with a minimal environment. Commands that work in an
interactive shell may fail in cron because the `PATH`, locale or environment
variables differ. Using absolute paths and explicitly defining required
environment variables reduces this risk.

The lab explicitly required root execution and output in `/tmp`. In production,
a predictable filename in a world-writable directory can create security and
reliability concerns. A safer design would use a dedicated directory with
restricted ownership and permissions.

### 13. Proof-of-Concept Testing

The sample command was intentionally simple.

The objective was to validate the scheduling infrastructure before deploying
actual automation scripts.

Supplementary illustrative examples:

```cron
0 0 * * * /opt/scripts/backup.sh
```

```cron
*/10 * * * * /opt/scripts/health_check.sh
```

```cron
0 6 * * * /opt/scripts/generate_report.sh
```

These scripts were not deployed during the assignment. They illustrate how the
validated scheduling mechanism could later be used for real operational work.

A proof of concept should test the mechanism with minimal variables. Once the
mechanism is confirmed, production jobs can be introduced with appropriate
logging, error handling and access controls.

### 14. Configuration Management

Repeating identical administrative operations manually across three servers
introduces the need for configuration management and orchestration.

Tools such as Ansible can automate package installation, service activation and
configuration deployment across multiple servers.

| Manual approach | Configuration management |
|---|---|
| Repeat commands on each host | Define the desired state once |
| Risk of drift between hosts | Consistent application |
| Difficult to audit | Version-controlled automation |
| Slow for large estates | Scales across many hosts |

Ansible was not used in this assignment. The manual workflow was appropriate for a
small proof of concept and provided direct visibility of each step.

## Verification Summary

| Requirement | Verification |
|---|---|
| Cronie installed on App Server 1 | Terminal evidence confirmed |
| Crond active and enabled on App Server 1 | Terminal evidence confirmed |
| Cronie installed on App Server 2 | Terminal evidence confirmed |
| Crond active and enabled on App Server 2 | Terminal evidence confirmed |
| Root crontab on App Server 2 | Terminal evidence confirmed |
| Automatic execution on App Server 2 | File contents confirmed as `hello` |
| Remaining server configuration | User reported completion |
| Official KodeKloud assessment | Not independently confirmed |

## Key Takeaways

- Installing a package and starting its service are separate operations.
- `systemctl start` affects the current runtime, while `systemctl enable` affects
  future boots.
- Each server requires independent package and crontab configuration.
- `crontab -e` validates and installs the saved schedule without a service
  restart.
- `crontab -l` verifies the installed schedule.
- Redirection with `>` truncates and rewrites the target file on each execution.
- Cron interprets schedules against the server's clock and timezone.
- Service logs and generated files provide complementary verification.
- Root crontabs increase the impact of errors and should be used deliberately.
- Manual multi-server work highlights the value of configuration management.

## Skills Acquired

- Linux task automation.
- Cron scheduling.
- Linux package management.
- Systemd service administration.
- Root and user crontab management.
- Shell output redirection.
- Service log inspection.
- Scheduled task verification.
- Multi-server administration.
- Operational troubleshooting.
- Configuration management fundamentals.

## Potential CV Achievement

Configured recurring root-level Cron jobs across Linux application servers,
installing and managing Cronie services and validating scheduled command execution
through service checks and generated file output.

## Related References

- [Linux Command Reference](../../resources/linux-command-reference.md)
- [Linux Administration Fundamentals](../../resources/linux-administration-fundamentals.md)
- [Linux and System Administration Track](../README.md)
- [Main Portfolio README](../../README.md)
