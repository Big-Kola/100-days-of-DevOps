# Ansible and Python Packaging Fundamentals

A cumulative reference for Ansible, Python package management and the Linux
concepts that control whether an installed command can actually be executed.
Detailed implementations remain in the assignment READMEs.

## Ansible Fundamentals

Ansible is an agentless automation and configuration management platform. A
controller connects to managed nodes, usually over SSH, and applies the desired
configuration.

| Term | Meaning |
|---|---|
| Controller or control node | The machine where Ansible is installed and from which automation runs. |
| Managed node | A remote system that Ansible configures. |
| Inventory | A list of managed hosts and their grouping. |
| Playbook | A YAML description of tasks to apply to hosts. |
| Task | A single unit of work in a playbook. |
| Module | The code that performs a task on a managed node. |
| Collection | A bundled set of modules, roles, plugins and documentation. |
| Idempotence | Reapplying the same configuration should not make unnecessary changes. |

Ansible is agentless: managed nodes do not need a dedicated Ansible agent.
Agentless does not mean prerequisite-free. Network connectivity, authentication
and the ability to execute remote commands are still required, and many modules
need Python on the managed node.

### Ansible community package vs ansible-core

| Component | Responsibility |
|---|---|
| Ansible community package | The automation engine bundled with selected collections. |
| `ansible-core` | The fundamental automation engine and built-in functionality. |

`ansible --version` reports the engine version, typically described as the
`ansible-core` version. `pip3 show ansible` reports the installed community
package version. The two numbers describe different layers of the installation.

Ansible distributions and version numbers change over time. The version installed
in a training lab is not automatically a recommendation for production use.

## Python Packaging

| Component | Purpose |
|---|---|
| Python | Programming language and runtime. |
| PyPI | The Python Package Index, a package repository. |
| `pip` / `pip3` | Installs and manages Python packages. |
| `venv` | Creates isolated Python environments. |
| `pipx` | Installs Python applications in isolated environments and exposes their commands. |

PyPI supplies packages, `pip` installs them and Python executes them. Ansible is
distributed as a Python package, so Python and `pip3` are prerequisites for a
`pip`-based installation.

### Version pinning and dependency resolution

| Approach | Meaning |
|---|---|
| Exact version | Requests one specific release, for example `ansible==4.8.0`. |
| Version range | Accepts a range of compatible releases. |
| Latest compatible | Accepts the newest release satisfying the constraints. |
| Reproducibility | The same inputs are expected to produce the same result. |

Exact pinning improves reproducibility but can also hold back security updates.
Dependency declarations must remain mutually compatible. When pip installs a
package, it resolves and installs the dependencies that the package requires.

Typical dependencies encountered in the Ansible ecosystem include:

| Dependency | Purpose |
|---|---|
| `ansible-core` | The automation engine. |
| `Jinja2` | Template rendering. |
| `PyYAML` | YAML processing. |
| `cryptography` | Cryptographic functionality. |
| `packaging` | Python package and version handling. |
| `resolvelib` | Dependency resolution functionality. |

Dependency versions should not be stated unless they were actually observed.

### Virtual environments

A virtual environment is an isolated Python environment with its own interpreter
and package directory.

- Activation places the environment's `bin` directory at the front of `PATH`.
- Packages installed inside the environment are not automatically available to
  other users or to the system interpreter.
- Deactivating returns the shell to its previous environment; it does not exit the
  shell.
- A centrally managed virtual environment can support shared CLI access when it is
  configured to expose its executables through a stable path.

### User-specific vs system-wide installation

| User-specific | System-wide |
|---|---|
| Usually scoped to a particular user. | Shared across system users. |
| May use personal directories. | Uses shared installation directories. |
| May require individual `PATH` configuration. | Uses globally accessible paths. |
| Useful for dependency isolation. | Useful for shared command-line tools. |

Installation scope and executable accessibility are related but separate
concerns. A package can be installed system-wide and still be undiscoverable if
its executable directory is missing from a user's `PATH`.

### Production considerations

- Running `pip` with elevated privileges modifies the system Python environment.
- PEP 668 marks some distributions' Python environments as externally managed and
  restricts system-wide `pip` installs.
- Shared environments can develop dependency conflicts.
- `pipx` and isolated environments are often preferable for command-line tools.
- Inspect existing symlink destinations before creating or forcing links.
- Use supported versions, verify package provenance and review dependencies.

## PATH and Command Discovery

`PATH` is a colon-separated environment variable containing directories that the
shell searches when resolving a command name.

```text
/usr/local/bin:/usr/bin:/bin
```

The shell searches from left to right and runs the first matching executable. If a
directory is absent from `PATH`, a command in that directory cannot be found by
name, even though the file exists and is executable.

| Concept | Explanation |
|---|---|
| Command discovery | Finding an executable for a typed command name. |
| Directory search order | Earlier entries take precedence. |
| Login shell | Reads profile files that can set `PATH`. |
| Non-login shell | May read a different set of startup files. |
| Absolute path | Bypasses `PATH` search. |
| Temporary change | Lasts for the current shell session. |
| Persistent change | Written to a shell startup file or system profile. |

Changing one user's `.bashrc` does not configure every user. System-wide profile
configuration can apply more broadly, but may still not affect every non-login
shell or execution environment.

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

This chain is the central lesson of the Ansible installation assignment. Global
installation and global accessibility are not the same thing.

## Symbolic Links

A symbolic link is a special file that points to another filesystem path. It is
similar to a shortcut.

| Symbolic link | Hard link |
|---|---|
| References another filesystem path. | References the same underlying inode. |
| Can cross filesystems. | Generally cannot cross filesystems. |
| Can become broken if the target disappears. | Can retain access after another filename is removed. |

Creating a symbolic link does not create another copy of the software. It provides
an alternative path to the existing file.

The following is a lab example, not a blanket production recommendation:

```bash
sudo ln -sf /usr/local/bin/ansible* /usr/bin/
```

The wildcard expands to matching executables. The `-f` option forces replacement
of conflicting destination entries where applicable, which can overwrite existing
files. On production systems, inspect existing files, package ownership and
permissions before creating links.

## Related Assignments

- [Linux Day 08 — System-Wide Ansible Installation](../linux-devops/day-08/README.md)
- [Linux Day 07 — Passwordless SSH Authentication](../linux-devops/day-07/README.md)
- [Linux Administration Fundamentals](linux-administration-fundamentals.md)
