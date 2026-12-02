# Day 08 — System-Wide Ansible Installation

- **Date:** 2 December 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** 100 Days of DevOps
- **Day:** 08

## Business Scenario

The Nautilus DevOps team evaluated automation and configuration management
solutions and selected Ansible because of its relatively simple setup and minimal
infrastructure requirements.

The team designated the jump host as the Ansible controller for managing other
servers within its infrastructure. The controller needed an exact Ansible version
that was available to system users without requiring each user to activate a
personal Python virtual environment.

## Task Requirements

- Install Ansible version 4.8.0 on the jump host.
- Use `pip3` as the installation mechanism.
- Ensure the Ansible command-line tools are globally accessible.
- Ensure system users can execute Ansible without activating a personal Python
  virtual environment.

The final assignment required Ansible 4.8.0. That exact version is used throughout
the successful implementation documentation.

## Implementation Environment

| Component | Value |
|---|---|
| Host | `jump-host` |
| Initial user | `thor` |
| Python version | 3.9.19 |
| Ansible community package | 4.8.0 |
| Ansible-core | 2.11.12 |
| Installation method | `pip3` |
| Python package directory | `/usr/local/lib/python3.9/site-packages` |
| Original executable | `/usr/local/bin/ansible` |
| Shared executable directory | `/usr/bin` |
| Verified users | `thor` and `root` |

## Task Interpretation

The requirement is not merely to install Ansible for one user. It is to install it
once on the controller and make the command available to other system users through
the standard command discovery mechanism.

Two separate concerns had to be satisfied:

1. **Installation scope** — the package must be installed in a shared Python
   environment, not a personal virtual environment.
2. **Executable accessibility** — the `ansible` command must be discoverable by
   system users through their `PATH`.

The successful implementation used a system-wide `pip3` installation and symbolic
links from `/usr/local/bin` into `/usr/bin`.

## Implementation

### Step 1 — Inspect Python Environment

The Python runtime and package installer were checked before installing anything:

```bash
python3 --version
```

```bash
pip3 --version
```

| Command | Purpose |
|---|---|
| `python3 --version` | Confirms that Python 3 is installed and reports its version. |
| `pip3 --version` | Confirms that the Python 3 package installer is available. |

The environment reported Python 3.9.19. Python and `pip3` are prerequisites for
this installation method because Ansible is distributed as a Python package and
`pip3` is the tool used to download and install it. If either were missing, the
selected installation approach could not proceed.

### Step 2 — Install Ansible System-Wide

The installation was performed with elevated privileges:

```bash
sudo pip3 install ansible==4.8.0
```

| Component | Purpose |
|---|---|
| `sudo` | Executes the installation with elevated privileges. |
| `pip3` | The Python 3 package installer. |
| `install` | Instructs pip to install the requested package. |
| `ansible` | The package name. |
| `==4.8.0` | Pins the installation to the exact required version. |

The successful implementation was performed outside a personal virtual
environment. Running `pip3` with `sudo` installs into the system Python
environment, which is shared by users of that interpreter, rather than into a
per-user environment such as `~/.local` or an activated `venv`.

### Step 3 — Verify Package Version

The installed community package was checked:

```bash
pip3 show ansible
```

Actual verified information:

```text
Name: ansible
Version: 4.8.0
Location: /usr/local/lib/python3.9/site-packages
Requires: ansible-core
```

This command reports metadata for the installed **Ansible community package**. It
confirms the package name, the exact version, where the Python files were
installed and which package it depends on. It is therefore the appropriate check
for the community package version, as distinct from the core engine version.

### Step 4 — Identify Executable Location

The executable path was inspected:

```bash
which ansible
```

Actual result:

```text
/usr/local/bin/ansible
```

The installed Python package directory and the executable directory are different
things:

| Location | Purpose |
|---|---|
| `/usr/local/lib/python3.9/site-packages` | Stores the installed Python modules and package data. |
| `/usr/local/bin` | Stores executable command scripts that users run. |

Python modules are imported by the interpreter, while executable scripts are
resolved as commands by the shell. A package installation typically places both
the importable code and one or more command wrappers.

### Step 5 — Ensure System-Wide Command Discovery

The implemented solution used symbolic links to make the Ansible executables
accessible through a standard system executable directory:

```bash
sudo ln -sf /usr/local/bin/ansible* /usr/bin/
```

| Component | Purpose |
|---|---|
| `sudo` | Provides permissions to modify system directories. |
| `ln` | Creates links between filesystem paths. |
| `-s` | Creates symbolic rather than hard links. |
| `-f` | Forces replacement of conflicting destination entries where applicable. |
| `ansible*` | Shell wildcard matching Ansible-related executables. |
| `/usr/local/bin/` | Original executable directory. |
| `/usr/bin/` | Destination directory containing the symbolic links. |

The wildcard expands to the Ansible-related files present in `/usr/local/bin`,
such as `ansible`, `ansible-playbook` and other companion commands. The links do
not install another copy of Ansible. They provide alternative paths to the existing
executable scripts.

#### Production caution

The successful lab implementation is not a blanket recommendation. The forced
wildcard operation can overwrite existing destination entries and should not be
used indiscriminately on production systems. Before creating links, an
administrator should inspect existing files, package ownership and permissions,
and confirm that replacing a destination entry will not break another package or
tool.

### Step 6 — Verify Ansible Functionality as Thor

The command was executed as the ordinary user:

```bash
ansible --version
```

Actual verified information:

```text
ansible [core 2.11.12]
ansible python module location = /usr/local/lib/python3.9/site-packages/ansible
executable location = /usr/local/bin/ansible
```

This output reports the **Ansible-core** engine version, the Python module
location and the executable path. It confirms that Thor can execute Ansible and
that the command resolves to the installed executable.

### Step 7 — Verify Accessibility as Root

A root login shell was opened:

```bash
sudo -i
```

The version and command path were then checked:

```bash
ansible --version
```

```bash
command -v ansible
```

Actual verified information:

```text
ansible [core 2.11.12]
executable location = /bin/ansible
```

The command discovery result was:

```text
/bin/ansible
```

The login shell was then left:

```bash
exit
```

The `/bin/ansible` result is consistent with Linux systems where `/bin` is linked
to `/usr/bin`. On such systems, `/bin/ansible` and `/usr/bin/ansible` resolve to
the same location. The merged filesystem relationship was not separately inspected,
so this is described as the likely explanation rather than a verified filesystem
fact.

## Technical Knowledge Acquired

### 1. Configuration Management

Configuration management is the practice of establishing and maintaining
consistent infrastructure configurations. Instead of changing servers by hand,
administrators describe the desired configuration and let a tool apply it
consistently.

Ansible can automate:

- Package installation.
- User account management.
- Configuration file deployment.
- Service administration.
- Application deployment.
- Multi-server administrative operations.

This relates directly to previous Linux assignments that involved manually
configuring multiple application servers. For example, disabling direct root SSH
login and scheduling cron jobs across servers can be expressed as repeatable
Ansible tasks rather than repeated manual commands.

### 2. Ansible Architecture

Ansible uses a controller and managed nodes:

| Term | Meaning |
|---|---|
| Controller or control node | The machine where Ansible is installed and from which automation is run. |
| Managed node | A remote machine that Ansible configures. |
| SSH | The usual transport for Linux managed nodes. |
| Agentless automation | Managed nodes do not require a dedicated Ansible agent. |
| Remote authentication | The controller must authenticate to managed nodes. |
| Python requirement | Many modules require Python on the managed node. |
| Centralised administration | One controller can manage many nodes. |

```text
Jump host — Ansible controller
             |
       SSH connections
      /       |       \
 App 1      App 2     App 3
```

Linux managed nodes commonly require Python for many Ansible modules, even though
they do not require a dedicated Ansible agent. The controller pushes modules and
executes them over the existing SSH connection.

### 3. Agent-Based vs Agentless Automation

| Agent-based | Agentless |
|---|---|
| Software must be installed and maintained on each managed host. | No dedicated agent is required on managed hosts. |
| The agent typically maintains a persistent connection or service. | Automation connects on demand, commonly over SSH. |
| Can offer rich local functionality. | Simpler to introduce and operate for many environments. |
| Adds lifecycle and upgrade overhead. | Relies on existing remote access mechanisms. |

Agentless does not mean there are no prerequisites. Network connectivity,
authentication and appropriate remote execution capabilities are still necessary.

### 4. Ansible vs Ansible-Core

| Component | Responsibility |
|---|---|
| Ansible community package | The automation engine bundled with selected collections. |
| Ansible-core | The fundamental automation engine and built-in functionality. |

The installed versions were:

- Ansible: 4.8.0.
- Ansible-core: 2.11.12.

`ansible --version` reports the core version because the executable is provided by
`ansible-core` and reports the engine it is running. `pip3 show ansible` reports
the installed community package version. The two numbers describe different
layers of the same installation.

### 5. PyPI, Python and pip3

| Component | Purpose |
|---|---|
| Python | Programming language and runtime. |
| PyPI | Python Package Index. |
| `pip3` | Python package installation utility. |
| Ansible | Python-distributed automation software. |

PyPI is a package repository. It supplies the package; `pip` downloads and installs
it; Python provides the execution environment. Ansible is distributed through this
ecosystem, which is why a Python runtime and a package installer are prerequisites.

### 6. Version Pinning

| Approach | Meaning |
|---|---|
| Exact version | Requests one specific release, such as `ansible==4.8.0`. |
| Version range | Accepts a range of compatible releases. |
| Latest compatible | Accepts the newest release satisfying stated constraints. |
| Reproducibility | The same inputs are expected to produce the same result. |
| Dependency compatibility | Dependencies must remain mutually compatible. |

The actual installation used exact version pinning. Pinning improves
reproducibility and avoids unexpected changes from a newer release.

Ansible 4.8.0 is a historical release required by the training assignment. It is
not a recommendation for modern production deployments.

### 7. Dependency Resolution

When installing a package, pip discovers its declared requirements and resolves a
set of versions that satisfy them. It then downloads and installs those packages.

| Dependency | Purpose |
|---|---|
| `ansible-core` | The automation engine. |
| `Jinja2` | Template rendering. |
| `PyYAML` | YAML processing. |
| `cryptography` | Cryptographic functionality. |
| `packaging` | Python package and version handling. |
| `resolvelib` | Dependency resolution functionality. |

The exact dependency versions were not captured in the supplied evidence, so they
are not stated here. `pip3 show ansible` confirmed the direct dependency on
`ansible-core`; the remaining packages are part of the wider dependency ecosystem
for typical Ansible releases.

### 8. Python Virtual Environments

A virtual environment is an isolated Python environment with its own interpreter
and package directory. It allows projects with conflicting dependency
requirements to coexist without affecting one another.

- Activation changes command discovery by placing the environment's `bin`
  directory at the front of `PATH`.
- Packages installed inside one user's virtual environment are not automatically
  available to other users or to the system interpreter.
- Deactivating a virtual environment returns the shell to the previous environment;
  it does not exit the shell.

A centrally managed virtual environment can also support shared CLI access if it is
appropriately configured, for example by exposing its `bin` directory through a
stable path. That was not the final implementation used in this lab. The final
implementation installed the package system-wide so that users did not need to
activate a personal environment.

### 9. User-Specific vs System-Wide Installation

| User-specific installation | System-wide installation |
|---|---|
| Usually scoped to a particular user. | Shared across system users. |
| May use personal directories. | Uses shared installation directories. |
| May require individual `PATH` configuration. | Uses globally accessible paths. |
| Useful for personal dependency isolation. | Useful for shared command-line tools. |

Installation scope and executable accessibility are related but separate concerns.
A package can be installed system-wide yet remain undiscoverable if its executable
directory is missing from a user's `PATH`. That distinction is the central lesson
of this assignment.

### 10. Linux Filesystem Hierarchy

| Directory | Purpose |
|---|---|
| `/usr/bin` | Standard system executable directory. |
| `/usr/local/bin` | Locally installed executable programs. |
| `/usr/local/lib` | Locally installed libraries. |
| `~/.local/bin` | User-specific executable directory. |
| `/bin` | Essential executable directory or merged-system alias. |
| `/etc/profile.d` | System-wide shell startup configuration scripts. |
| `site-packages` | Installed Python modules and packages. |

Python modules and executable scripts are installed in different directories
because they serve different purposes: modules are imported by the interpreter,
while executable scripts are found and launched by the shell.

### 11. PATH Environment Variable

`PATH` is a colon-separated environment variable containing directories that the
shell searches when resolving a command name.

```text
/usr/local/bin:/usr/bin:/bin
```

The shell searches from left to right and runs the first matching executable it
finds.

| Concept | Explanation |
|---|---|
| Command discovery | The process of finding an executable for a typed command name. |
| Directory search order | Earlier entries take precedence over later entries. |
| User-specific variables | Each user's shell can have a different `PATH`. |
| Root vs ordinary user environments | `sudo -i` may start a cleaner login environment. |
| Login shells | Login shells read profile files that can set `PATH`. |
| Absolute executable paths | Typing a full path bypasses command discovery. |
| Temporary vs persistent changes | Shell assignments last for the session; profile files persist. |

In earlier troubleshooting during this exercise, root's environment did not include
`/usr/local/bin`, even though the Ansible executable existed there. That
demonstrates that installed software can remain undiscoverable through a command
name when its directory is missing from `PATH`.

### 12. Symbolic Links

A symbolic link is a special file that points to another filesystem path. It is
similar to a shortcut.

```text
/usr/bin/ansible
        |
        | Symbolic link
        v
/usr/local/bin/ansible
        |
        v
Shared Python installation
```

| Symbolic link | Hard link |
|---|---|
| References another filesystem path. | References the same underlying inode. |
| Can cross filesystems. | Generally cannot cross filesystems. |
| Can become broken if the target disappears. | Can retain access after another filename is removed. |

Symbolic links were suitable because they make the existing executable
discoverable through a directory already present in typical `PATH` settings,
without duplicating the software.

### 13. Temporary vs Persistent PATH Changes

- Shell environment variables exist for the life of the shell process.
- `export PATH=...` modifies the current shell environment.
- Shell startup files such as `.bashrc` or `.profile` apply to particular shells.
- System-wide profile configuration can apply to many users.
- Existing sessions may not see changes made to startup files.
- Newly created sessions read startup files again.
- Changing one user's `.bashrc` is insufficient for every user.

Profile-based `PATH` modifications may not apply to every non-login shell or
execution environment. This is reference material rather than part of the final
successful implementation.

### 14. Global Installation vs Global Accessibility

This is the central technical lesson of today's assignment:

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

Global accessibility requires both appropriate installation and command discovery.
Installing a package is necessary but not sufficient if users cannot find or
execute the resulting command.

### 15. Command Execution vs Administrative Authorisation

All users being able to execute Ansible does not mean they can automatically
administer every remote server. Remote access remains subject to:

- SSH credentials.
- Network access.
- Remote user permissions.
- Sudo policies.
- File permissions.
- Authentication and authorisation.

This relates to the earlier passwordless SSH assignment. Making Ansible available
as a command is separate from granting the credentials and privileges needed to
manage remote hosts.

### 16. Production Considerations

- Running `pip` with elevated privileges can affect the system Python environment.
- PEP 668 marks some distributions' Python environments as externally managed and
  restricts system-wide `pip` installs.
- Installing into a shared environment can create or expose dependency conflicts.
- A shared virtual environment can provide isolation and controlled access.
- `pipx` installs Python applications into isolated environments and exposes their
  commands, which is often preferable for CLI tools.
- Unnecessary system package modifications increase operational risk.
- Symbolic link destinations should be inspected before links are created.
- Secure software version management includes supported versions, provenance and
  dependency review.

Alternative tools were not used because the assignment specifically required
`pip3`.

## Verification Summary

| Requirement | Result |
|---|---|
| Ansible installed using `pip3` | Confirmed |
| Exact required version | 4.8.0 |
| Ansible-core | 2.11.12 |
| System-wide package installation | Confirmed |
| Thor execution | Confirmed |
| Root execution | Confirmed |
| Shared command discovery | Confirmed |
| Every ordinary user tested individually | No |
| Official KodeKloud assessment | Not independently captured |

Other users with standard `PATH` settings and executable permissions are expected
to have access. No claim is made that every individual account was tested.

## Key Takeaways

- Ansible is a Python package, so Python and `pip3` are prerequisites.
- `pip3 show ansible` reports the community package version; `ansible --version`
  reports the core engine version.
- Installing a package and making its command discoverable are separate concerns.
- `PATH` controls command discovery, with earlier directories taking precedence.
- Symbolic links can expose an executable through a standard directory without
  duplicating it.
- Forced wildcard link creation is risky on production systems.
- System-wide installation is appropriate for shared command-line tooling, but it
  carries dependency and maintenance risks.
- Version pinning improves reproducibility.
- `pipx` and isolated environments are safer alternatives for many modern
  deployments.
- Being able to run Ansible does not grant remote administrative privileges.

## Skills Acquired

- Ansible installation and controller preparation.
- Python package management.
- Version pinning.
- Dependency resolution.
- Virtual environment fundamentals.
- Linux filesystem hierarchy.
- `PATH` troubleshooting.
- Symbolic link management.
- System-wide software configuration.
- Multi-user executable verification.

## Potential CV Achievement

Configured a Linux-based Ansible control node by installing a pinned software
version through `pip3`, resolving system-wide executable discovery and validating
access across privileged and ordinary user environments.

## Related References

- [Ansible Fundamentals](../../resources/ansible-fundamentals.md)
- [Linux Administration Fundamentals](../../resources/linux-administration-fundamentals.md)
- [Linux Command Reference](../../resources/linux-command-reference.md)
- [Day 07 — Passwordless SSH Authentication from a Jump Host](../day-07/README.md)
- [Linux and System Administration Track](../README.md)
- [Main Portfolio README](../../README.md)
- [Ansible 4.8.0 on PyPI](https://pypi.org/project/ansible/4.8.0/)
