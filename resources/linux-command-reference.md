# Linux Command Reference

A cumulative reference of commands used across Linux and 100 Days of DevOps
assignments. The **Source** column records where each command was used or whether
it is a supplementary example.

## Remote Access and Identity

| Command | Purpose | Source |
|---|---|---|
| `ssh username@hostname` | Establishes a secure remote connection. | Days 01–07 |
| `ssh -o BatchMode=yes user@host command` | Runs a remote command while disabling interactive authentication prompts. | Days 07 and 10 |
| `hostname` | Displays the current system hostname. | Day 01 |
| `whoami` | Displays the current effective username. | Day 01 |
| `exit` | Terminates the current shell or SSH session. | Days 03 and 07 |

## SSH Keys and Authentication

| Command | Purpose | Source |
|---|---|---|
| `ssh-keygen -t ed25519` | Generates an ED25519 public/private key pair. | Days 07 and 10 |
| `ssh-copy-id user@host` | Installs the local public key in a remote account's `authorized_keys`. | Days 07 and 10 |
| `ls -la ~/.ssh/` | Lists the user's SSH directory, including hidden entries and permissions. | Days 07 and 10 |

## Filesystem Navigation and Inspection

| Command | Purpose | Source |
|---|---|---|
| `pwd` | Displays the current working directory. | Day 04 |
| `ls` | Lists non-hidden directory contents. | Day 04 |
| `ls -a` | Lists directory contents including hidden files. | Reference |
| `ls -l` | Displays detailed file information. | Days 03–04, Day 06 reference |
| `cd` | Changes the current working directory. | Day 04 |
| `cat` | Displays file contents. | Day 06 verification |
| `which` | Locates an executable within the command search path. | Days 01 and 05 |

## User and Account Management

| Command | Purpose | Source |
|---|---|---|
| `sudo` | Executes an authorised command with elevated privileges. | Days 01–06 |
| `useradd` | Creates a Linux user account. | Days 01–02 |
| `useradd -s` | Specifies a user's login shell. | Day 01 |
| `useradd -e` | Specifies an account expiration date. | Day 02 |
| `usermod` | Modifies an existing user account. | Reference |
| `id` | Displays user and group identity information. | Day 01 verification |
| `getent passwd` | Retrieves user account information. | Day 01 verification |
| `chage -l` | Lists account and password ageing information. | Day 02 |
| `chage -E` | Configures account expiration. | Reference |

## Package Management

| Command | Purpose | Source |
|---|---|---|
| `rpm -q cronie` | Queries whether the cronie package is recorded in the RPM database. | Day 06 verification |
| `rpm -q selinux-policy selinux-policy-targeted policycoreutils libselinux-utils policycoreutils-python-utils setools-console` | Queries the six SELinux packages. | Day 05 |
| `yum install cronie` | Installs cronie using the yum-compatible interface. | Day 06 research |
| `dnf install -y cronie` | Installs cronie using DNF and answers the confirmation prompt automatically. | Day 06 reference |
| `dnf repolist enabled` | Lists enabled package repositories. | Day 05 reference |
| `dnf install -y selinux-policy selinux-policy-targeted policycoreutils libselinux-utils` | Installs the core SELinux packages and dependencies. | Day 05 |
| `dnf install -y policycoreutils-python-utils setools-console` | Installs additional SELinux management and analysis utilities. | Day 05 |

## Cron and Scheduled Tasks

| Command | Purpose | Source |
|---|---|---|
| `crontab -e` | Edits the current user's crontab. | Day 06 |
| `sudo crontab -e` | Edits root's crontab under normal sudo configuration. | Day 06 |
| `sudo EDITOR=vi crontab -e` | Opens the crontab editor explicitly with Vi. | Day 06 alternative |
| `crontab -l` | Lists the current user's crontab. | Day 06 |
| `sudo crontab -l` | Lists root's crontab. | Day 06 |
| `sudo crontab -u tony -e` | Edits Tony's crontab as an administrator. | Reference |
| `crontab -r` | Removes the current user's entire crontab. | Reference |
| `date` | Displays the system date, time and timezone. | Day 06 |

## Files, Directories and Configuration

| Command | Purpose | Source |
|---|---|---|
| `mkdir -p` | Creates a directory and missing parent directories. | Day 03 |
| `cp` | Copies files. | Days 03 and 05 |
| `cp /etc/selinux/config /etc/selinux/config.bak` | Creates a backup of the SELinux configuration before editing. | Day 05 |
| `vi` | Opens a terminal-based text editor. | Days 03 and 05 |
| `vim` | Opens the Vi Improved text editor. | Reference |
| `grep` | Searches and filters text. | Days 03 and 05 |
| `grep '^SELINUX=' /etc/selinux/config` | Displays the active SELINUX setting while excluding commented examples. | Day 05 |
| `cat /etc/os-release` | Displays operating system identification information. | Day 05 |
| `ls -l /etc/selinux/config*` | Lists the SELinux configuration file and its backup. | Day 05 |

## SELinux

| Command | Purpose | Source |
|---|---|---|
| `sestatus` | Displays the current SELinux status and policy information. | Day 05 |
| `getenforce` | Displays the current SELinux mode. | Reference |
| `setenforce` | Switches an active SELinux system between enforcing and permissive modes. | Reference |
| `semanage` | Manages SELinux policy settings, contexts and port mappings. | Day 05 utility check |
| `restorecon` | Restores expected SELinux security contexts. | Day 05 utility check |
| `setsebool` | Changes SELinux policy boolean settings. | Day 05 utility check |
| `ls -Z` | Displays file security contexts. | Reference |
| `ls -lZ` | Displays long file details with security contexts. | Reference |
| `ps -eZ` | Displays processes with their SELinux contexts. | Reference |

## SSH Server and Service Management

| Command | Purpose | Source |
|---|---|---|
| `sshd -t` | Validates SSH server configuration. | Day 03 |
| `sshd -T` | Displays effective global SSH configuration. | Day 03 |
| `systemctl start` | Starts a systemd-managed service immediately. | Day 06 |
| `systemctl enable` | Configures a service to start automatically at boot. | Day 06 |
| `systemctl enable --now` | Enables and immediately starts a service. | Day 06 reference |
| `systemctl restart` | Restarts a systemd-managed service. | Day 03 |
| `systemctl status` | Displays service status information. | Reference |
| `systemctl is-active` | Checks whether a service is active. | Days 03 and 06 |
| `systemctl is-enabled` | Checks whether a service is configured to start at boot. | Day 06 |
| `journalctl -u crond --no-pager -n 30` | Displays the latest 30 journal entries for the crond unit. | Day 06 |

## Service Diagnostics and Database Verification

| Command | Purpose | Source |
|---|---|---|
| `systemctl status mariadb` | Displays MariaDB unit state and recent diagnostic information. | Day 09 |
| `systemctl status mariadb --no-pager` | Displays detailed service status without opening a pager. | Day 09 |
| `systemctl start mariadb` | Starts the MariaDB service immediately. | Day 09 |
| `systemctl enable mariadb` | Creates boot-time relationships for the MariaDB service. | Day 09 |
| `journalctl -u mariadb -n 50 --no-pager` | Shows the latest 50 MariaDB journal entries without a pager. | Day 09 |
| `sudo ls -ld /var/lib/mysql` | Displays ownership and permissions for the database directory itself. | Day 09 |
| `sudo chown mysql:mysql /var/lib/mysql` | Changes the directory owner and group to `mysql` without recursion. | Day 09 |
| `sudo ss -tlnp \| grep ':3306'` | Shows TCP listening sockets and filters the MariaDB port. | Day 09 |
| `sudo mariadb -e "SELECT 1;"` | Executes a lightweight read-only SQL verification query. | Day 09 |

## Shell Output Redirection and File Inspection

| Command | Purpose | Source |
|---|---|---|
| `echo hello` | Writes text to standard output. | Day 06 |
| `echo hello > /tmp/cron_text` | Redirects standard output to a file, creating or truncating it. | Day 06 |
| `>>` | Appends output to a file instead of truncating it. | Reference |
| `stat /tmp/cron_text` | Displays detailed file metadata, including modification time. | Reference |
| `ls -l /tmp/cron_text` | Displays file permissions, ownership, size and modification time. | Reference |

## Backup, Archives and Integrity

| Command | Purpose | Source |
|---|---|---|
| `rpm -q zip` | Queries whether the ZIP package is installed. | Day 10 |
| `zip -r archive.zip directory/` | Creates a ZIP archive recursively. | Day 10 |
| `scp -o BatchMode=yes file user@host:/path/` | Copies a file over SSH without interactive prompts. | Day 10 |
| `bash -n script.sh` | Checks Bash syntax without executing the script. | Day 10 |
| `sha256sum file` | Computes a SHA-256 digest for integrity verification. | Day 10 |
| `ls -lh file` | Displays a human-readable long listing. | Day 10 |
| `ls -ld directory` | Displays the directory itself rather than its contents. | Day 10 |

> `scp` uses SSH for authentication and transport. The `-o BatchMode=yes` option
> prevents password and host-key prompts, so unattended jobs require prior key
> authentication and host-key trust.

## Permissions

| Command | Purpose | Source |
|---|---|---|
| `chmod` | Modifies file permissions. | Day 04 |
| `chmod a+rx` | Grants read and execute permissions to owner, group and others. | Day 04 |
| `chmod a+x` | Grants execute permission to all categories without read permission. | Day 04 comparison |
| `chmod 755` | Sets owner `rwx`, group `r-x`, others `r-x`. | Day 10 |
| `chmod 750` | Sets owner `rwx`, group `r-x`, others no access. | Reference |
| `chmod 600` | Sets owner read and write, with no group or other access. | Reference |
| `chown` | Changes file or directory ownership. | Day 09 |
| `chown -R` | Changes ownership recursively across a directory tree. | Reference; use only with evidence |
| `chgrp` | Changes group ownership without changing the owner. | Reference |

> Commands marked **Reference** are supplementary revision examples and were not
> executed during these assignments.
