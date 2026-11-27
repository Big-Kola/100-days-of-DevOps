# Linux Command Reference

A cumulative reference of commands used across Linux and 100 Days of DevOps
assignments. The **Source** column records where each command was used or whether
it is a supplementary example.

## Remote Access and Identity

| Command | Purpose | Source |
|---|---|---|
| `ssh username@hostname` | Establishes a secure remote connection. | Days 01–04 |
| `hostname` | Displays the current system hostname. | Day 01 |
| `whoami` | Displays the current effective username. | Day 01 |
| `exit` | Terminates the current shell or SSH session. | Day 03 |

## Filesystem Navigation and Inspection

| Command | Purpose | Source |
|---|---|---|
| `pwd` | Displays the current working directory. | Day 04 |
| `ls` | Lists non-hidden directory contents. | Day 04 |
| `ls -a` | Lists directory contents including hidden files. | Reference |
| `ls -l` | Displays detailed file information. | Days 03–04 |
| `cd` | Changes the current working directory. | Day 04 |
| `cat` | Displays file contents. | Reference |
| `which` | Locates an executable within the command search path. | Day 01 |

## User and Account Management

| Command | Purpose | Source |
|---|---|---|
| `sudo` | Executes an authorised command with elevated privileges. | Days 01–04 |
| `useradd` | Creates a Linux user account. | Days 01–02 |
| `useradd -s` | Specifies a user's login shell. | Day 01 |
| `useradd -e` | Specifies an account expiration date. | Day 02 |
| `usermod` | Modifies an existing user account. | Reference |
| `id` | Displays user and group identity information. | Day 01 verification |
| `getent passwd` | Retrieves user account information. | Day 01 verification |
| `chage -l` | Lists account and password ageing information. | Day 02 |
| `chage -E` | Configures account expiration. | Reference |

## Files, Directories and Configuration

| Command | Purpose | Source |
|---|---|---|
| `mkdir -p` | Creates a directory and missing parent directories. | Day 03 |
| `cp` | Copies files. | Day 03 |
| `vi` | Opens a terminal-based text editor. | Day 03 |
| `vim` | Opens the Vi Improved text editor. | Reference |
| `grep` | Searches and filters text. | Day 03 |

## SSH Server and Service Management

| Command | Purpose | Source |
|---|---|---|
| `sshd -t` | Validates SSH server configuration. | Day 03 |
| `sshd -T` | Displays effective global SSH configuration. | Day 03 |
| `systemctl restart` | Restarts a systemd-managed service. | Day 03 |
| `systemctl status` | Displays service status information. | Reference |
| `systemctl is-active` | Checks whether a service is active. | Day 03 |

## Permissions

| Command | Purpose | Source |
|---|---|---|
| `chmod` | Modifies file permissions. | Day 04 |
| `chmod a+rx` | Grants read and execute permissions to owner, group and others. | Day 04 |
| `chmod a+x` | Grants execute permission to all categories without read permission. | Day 04 comparison |
| `chmod 750` | Sets owner `rwx`, group `r-x`, others no access. | Reference |
| `chmod 600` | Sets owner read and write, with no group or other access. | Reference |

> Commands marked **Reference** are supplementary revision examples and were not
> executed during these assignments.
