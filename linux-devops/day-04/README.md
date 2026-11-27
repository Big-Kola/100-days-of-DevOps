# Day 04 — Bash Script Execution Permissions

- **Date:** 27 November 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** 100 Days of DevOps

## Business Scenario

The xFusionCorp Industries system administration team developed a Bash script
named `xfusioncorp.sh` to automate backup operations.

The script had been distributed to the required servers but lacked the necessary
executable permissions on App Server 3.

The organisation required all users to be capable of executing the script
directly.

## Task Requirements

- Connect to App Server 3 (`stapp03`).
- Locate the script at `/tmp/xfusioncorp.sh`.
- Grant permissions that allow the owner, group and others to execute the script
  directly.
- Avoid granting unnecessary write permissions.
- Verify the final file permissions.

## Task Interpretation

The organisation already has an automation script.

The issue is associated with Linux file permissions rather than the contents of
the script.

The appropriate solution is to modify the file's permission bits using `chmod`.

Because Bash scripts generally need to be readable by the interpreter when
executed under an ordinary user account, both read and execute permissions are
required in this particular scenario.

Write permissions are unnecessary and would introduce additional security risks.

The selected configuration therefore follows the principle of least privilege.

## Implementation

### Step 1 — Connect to App Server 3

```bash
ssh banner@stapp03
```

Establishes a secure connection to the application server.

### Step 2 — Identify the current working directory

```bash
pwd
```

The actual output was:

```text
/home/banner
```

The command displays the absolute path of the current working directory.

### Step 3 — Navigate to the script location

```bash
cd /tmp
ls
```

- `cd /tmp` changes the working directory to `/tmp`.
- `ls` lists the non-hidden contents of the directory.

The directory listing confirmed the presence of:

```text
xfusioncorp.sh
```

### Step 4 — Inspect the existing file permissions

```bash
ls -l xfusioncorp.sh
```

The actual recorded output was:

```text
---------- 1 root root 40 Nov 27 10:54 xfusioncorp.sh
```

The file belonged to the root user and root group.

The permission bits were `000`, meaning that no ordinary read, write or execute
permissions were assigned to any of the three user categories.

### Step 5 — Grant the required permissions

The documented solution was:

```bash
sudo chmod a+rx xfusioncorp.sh
```

An equivalent command using the absolute path is:

```bash
sudo chmod a+rx /tmp/xfusioncorp.sh
```

Both path variants represent the same operation. The exact final command spelling
was not independently captured, so both are not claimed as separately executed.

| Component | Purpose |
|---|---|
| `sudo` | Executes the command with elevated privileges. |
| `chmod` | Changes file permissions. |
| `a` | Represents owner, group and others. |
| `+` | Adds permissions without removing existing permissions. |
| `r` | Grants read permission. |
| `x` | Grants execute permission. |

The command does not grant write permission.

### Step 6 — Verify the permissions

```bash
ls -l /tmp/xfusioncorp.sh
```

The learner confirmed the resulting permission string:

```text
-r-xr-xr-x
```

This corresponds to numerical permissions `555`.

## Technical Concepts and Knowledge Gained

### Linux Directory Structure

Linux organises files within a hierarchical directory structure beginning at the
root directory `/`.

| Directory | Purpose |
|---|---|
| `/` | Root of the filesystem hierarchy. |
| `/home` | Home directories for ordinary users. |
| `/root` | Home directory of the root user. |
| `/etc` | System-wide configuration files. |
| `/tmp` | Temporary files and directories. |
| `/usr` | Installed programs, libraries and other system resources. |
| `/var` | Variable application and system data, including many logs. |

The tilde symbol `~` represents the current user's home directory.

### Absolute and Relative Paths

An absolute path specifies a file's location beginning from the root directory.

Example:

```text
/tmp/xfusioncorp.sh
```

A relative path identifies a file relative to the current working directory.

Examples:

```text
xfusioncorp.sh
./xfusioncorp.sh
```

An absolute path allows administrators to reference a file without first
navigating to its directory.

### File Ownership

Linux files have an associated owner and group.

For the original file:

```text
---------- 1 root root 40 Nov 27 10:54 xfusioncorp.sh
```

The first `root` identifies the file owner.

The second `root` identifies the file's associated group.

Ownership determines which permission category applies to a particular user.

File permissions determine the operations that category is allowed to perform.

The root account normally has additional privileges that allow it to bypass many
ordinary file permission restrictions.

### Understanding the Output of `ls -l`

| Component | Meaning |
|---|---|
| `----------` | File type and permission bits. |
| `1` | Number of hard links. |
| First `root` | File owner. |
| Second `root` | File group. |
| `40` | File size in bytes. |
| `Nov 27 10:54` | Last modification date and time. |
| `xfusioncorp.sh` | Filename. |

### Linux User Permission Categories

Linux ordinary file permissions are divided into three categories.

| Category | Symbol | Meaning |
|---|---|---|
| Owner | `u` | The user who owns the file. |
| Group | `g` | Applicable members of the file's associated group. |
| Others | `o` | Users who do not fall into the owner or applicable group category. |
| All | `a` | All three permission categories. |

The `a` symbol is a convenient way to target all categories simultaneously when
using symbolic chmod notation.

### Read, Write and Execute Permissions

Linux provides three fundamental permission types.

| Permission | Symbol | Numerical value | Meaning for regular files |
|---|---|---|---|
| Read | `r` | 4 | Allows reading the file contents. |
| Write | `w` | 2 | Allows modifying the file contents. |
| Execute | `x` | 1 | Allows attempting to execute the file as a program or script. |

Permissions can be combined by adding their numerical values.

| Numerical value | Symbolic form | Meaning |
|---|---|---|
| 0 | `---` | No permissions. |
| 1 | `--x` | Execute only. |
| 2 | `-w-` | Write only. |
| 3 | `-wx` | Write and execute. |
| 4 | `r--` | Read only. |
| 5 | `r-x` | Read and execute. |
| 6 | `rw-` | Read and write. |
| 7 | `rwx` | Read, write and execute. |

### Interpreting Linux Permission Strings

Consider the final permission string:

```text
-r-xr-xr-x
```

It contains ten characters.

```text
-    r-x    r-x    r-x
│     │      │      │
│     │      │      └── Others
│     │      └───────── Group
│     └──────────────── Owner
└────────────────────── File type
```

The first character indicates the file type.

The remaining nine characters are divided into three groups of three characters.

Each group always follows the order:

```text
rwx
```

A hyphen replaces any permission that has not been granted.

For example:

```text
r-x
```

The middle hyphen occupies the position normally used for write permission.

### Common Linux File Types

| First character | File type |
|---|---|
| `-` | Regular file. |
| `d` | Directory. |
| `l` | Symbolic link. |
| `b` | Block device. |
| `c` | Character device. |
| `s` | Socket. |
| `p` | Named pipe. |

Examples:

```text
-rwxr-xr-x
drwxr-xr-x
```

The first example represents a regular file, while the second represents a
directory.

### Numerical Chmod Permissions

Numerical chmod notation uses three digits to specify the ordinary permission
bits for the owner, group and others.

Example:

```bash
chmod 600 file.sh
```

Result:

```text
-rw-------
```

Explanation:

- Owner: 6 = 4 + 2 = read and write.
- Group: 0 = no permissions.
- Others: 0 = no permissions.

Another example:

```bash
chmod 750 deploy.sh
```

Result:

```text
-rwxr-x---
```

Explanation:

- Owner: read, write and execute.
- Group: read and execute.
- Others: no permissions.

Numerical chmod notation replaces the ordinary permission bits across all three
categories.

### Symbolic Chmod Permissions

Symbolic notation allows targeted modifications.

The general syntax is:

```bash
chmod category operator permissions filename
```

In practice, the category, operator and permission symbols are written together.

The available operators are:

| Operator | Purpose |
|---|---|
| `+` | Adds specified permissions. |
| `-` | Removes specified permissions. |
| `=` | Sets the specified category to the requested permissions. |

Examples:

```bash
chmod u+x file.sh
```

Adds execute permission to the owner.

```bash
chmod g+w file.sh
```

Adds write permission to the group.

```bash
chmod o+rw file.sh
```

Adds read and write permissions to others while preserving their existing execute
permission, if present.

```bash
chmod a-x file.sh
```

Removes execute permission from all three categories.

```bash
chmod o=rw file.sh
```

Sets others' ordinary permission bits to exactly read and write.

### Adding, Removing and Replacing Permissions

The following examples independently start from numerical permissions `755`.

Original permission string:

```text
-rwxr-xr-x
```

| Command | Result | Numerical value |
|---|---|---|
| `chmod o+rw file.sh` | `-rwxr-xrwx` | 757 |
| `chmod o=rw file.sh` | `-rwxr-xrw-` | 756 |
| `chmod o-x file.sh` | `-rwxr-xr--` | 754 |
| `chmod 600 file.sh` | `-rw-------` | 600 |

The `+` operator does not replace existing permissions.

The `-` operator removes only the specified permissions.

The `=` operator sets the ordinary permission bits of the selected category.

### Combining Multiple Chmod Operations

Multiple symbolic permission operations can be combined using commas.

Example:

```bash
chmod u+x,g-w,o+r file.sh
```

This command:

- Adds execute permission to the owner.
- Removes write permission from the group.
- Adds read permission to others.

Suppose the initial permissions are:

```text
-rw-r-x--x
```

The resulting permissions would be:

```text
-rwxr-xr-x
```

The numerical value changes from `651` to `755`.

### Comparing Execute-Only and Read-Execute Permissions

The original assignment file had permissions `000`.

Using:

```bash
chmod a+x xfusioncorp.sh
```

Would produce:

```text
---x--x--x
```

This grants execute permission to all categories but does not grant read
permission.

Bash scripts generally require the interpreter to read their contents when
executed by ordinary users.

Therefore:

```bash
chmod a+rx xfusioncorp.sh
```

Produces:

```text
-r-xr-xr-x
```

This provides the read and execute permissions necessary for ordinary script
execution without granting unnecessary write access.

Other prerequisites for successful execution, such as an appropriate interpreter
and accessible directories, must also be satisfied.

### Common Permission Configurations

| Numerical | Symbolic | Typical purpose |
|---|---|---|
| 600 | `-rw-------` | Private file accessible to the owner. |
| 644 | `-rw-r--r--` | Readable file that only the owner may modify. |
| 700 | `-rwx------` | Private executable accessible to the owner. |
| 750 | `-rwxr-x---` | Executable restricted to the owner and group. |
| 755 | `-rwxr-xr-x` | Executable readable and runnable by everyone. |
| 555 | `-r-xr-xr-x` | Readable and executable by everyone, without ordinary write permissions. |
| 777 | `-rwxrwxrwx` | Full permissions for all three categories; generally inappropriate for sensitive files. |

The appropriate configuration depends on the actual operational and security
requirements.

### Principle of Least Privilege

The principle of least privilege requires granting only the permissions necessary
for a user or application to perform its intended function.

The task required users to execute a backup script, not modify it.

Granting `777` would unnecessarily allow ordinary users to modify the script.

If a privileged automation process later executed the modified script, this could
lead to unauthorised operations, data exposure or disruption of services.

The selected `555` permission configuration avoids unnecessary write access.

### Practical DevOps Application — Deployment Script Security

Consider an illustrative deployment script with the following requirements:

- Owner can read, modify and execute.
- Group can read and execute.
- Others have no access.

The appropriate numerical command is:

```bash
chmod 750 deploy.sh
```

If the original permissions are `777`, the following symbolic command achieves
the same result:

```bash
chmod g-w,o-rwx deploy.sh
```

A symbolic command that explicitly sets the required ordinary permissions
regardless of their initial values is:

```bash
chmod u=rwx,g=rx,o= deploy.sh
```

The resulting permission string is:

```text
-rwxr-x---
```

This example demonstrates how Linux permission management applies directly to
CI/CD pipelines, deployment automation and infrastructure security.

These deployment script commands are supplementary learning examples, not
commands executed during the backup script assignment.

## Verification

Initial recorded file permissions:

```text
----------
```

Final learner-confirmed file permissions:

```text
-r-xr-xr-x
```

| Requirement | Final configuration |
|---|---|
| Target server | `stapp03` |
| Script path | `/tmp/xfusioncorp.sh` |
| File owner | `root` |
| File group | `root` |
| Owner read and execute | Granted |
| Group read and execute | Granted |
| Others read and execute | Granted |
| Ordinary write permissions | Not granted |
| Numerical permissions | 555 |

The backup script itself was not required to be executed as part of the
permission configuration. Functional execution was not tested within the supplied
record.

**Verification status:** Final file permission string confirmed by the learner.
Official KodeKloud assessment result is not available in the supplied record.

## Key Takeaways

- File permissions can be changed without modifying file contents.
- Linux permission strings contain a file type character followed by nine
  permission characters.
- Read, write and execute have numerical values of 4, 2 and 1.
- Symbolic chmod notation supports targeted additions, removals and replacements.
- Numerical chmod notation sets ordinary permissions across all three categories.
- Bash scripts generally require read and execute permissions for ordinary direct
  execution.
- Administrative scripts should not receive unnecessary write permissions.
- File permissions are an important component of infrastructure and CI/CD
  security.

## Skills Acquired

- Linux filesystem navigation.
- Absolute and relative path usage.
- File ownership interpretation.
- Symbolic and numerical permission management.
- Bash script access configuration.
- Administrative privilege management.
- Linux security fundamentals.
- Principle of least privilege.
- Configuration verification.

## Potential CV Achievement

Configured Linux file permissions to enable backup script execution across all
user categories while maintaining appropriate access controls and applying the
principle of least privilege.
