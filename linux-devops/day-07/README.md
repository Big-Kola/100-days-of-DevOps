# Day 07 — Passwordless SSH Authentication from a Jump Host

- **Date:** 1 December 2026
- **Learning platform:** KodeKloud Engineer
- **Learning track:** 100 Days of DevOps
- **Day:** 07

## Business Scenario

The xFusionCorp Industries system administration team has deployed scripts on the
jump host to automate recurring administrative operations across application
servers in the Stratos Datacenter.

These scripts require non-interactive SSH authentication to connect to remote
servers without manually entering account passwords.

The objective is to establish SSH key-based authentication from the `thor`
account on the jump host to the respective administrative users on all three
application servers.

## Task Requirements

| Source user | Destination server | Destination user |
|---|---|---|
| thor | stapp01 | tony |
| thor | stapp02 | steve |
| thor | stapp03 | banner |

Configure passwordless SSH authentication for these specific accounts.

The assignment does not require disabling password-based authentication globally
or changing sudo authentication requirements.

## Infrastructure Environment

| Server | Hostname | Destination user |
|---|---|---|
| Jump host | `jump-host` | `thor` |
| Application Server 1 | `stapp01` | `tony` |
| Application Server 2 | `stapp02` | `steve` |
| Application Server 3 | `stapp03` | `banner` |

The jump host is the point from which the automation scripts initiate their
connections. The application servers are the destinations that must trust the
key presented by Thor's SSH client.

## Task Interpretation

The requirement is to allow Thor to authenticate to three destination accounts
without typing a password. The selected approach was SSH public key
authentication:

1. Create an asymmetric key pair under Thor's account on the jump host.
2. Retain the private key locally with restrictive permissions.
3. Install the public key in each destination account's `authorized_keys` file.
4. Verify that each connection succeeds without a password prompt.

Two constraints shaped the implementation:

- The change is scoped to the named accounts. It is not a global SSH server
  policy change.
- Sudo authentication is a separate mechanism and was left unchanged.

## Implementation

### Step 1 — Inspect Existing SSH Configuration

The SSH directory under Thor's home directory was inspected:

```bash
ls -la ~/.ssh/
```

The initial inspection indicated that an existing SSH directory was not present.

| Component | Purpose |
|---|---|
| `ls` | Lists directory contents. |
| `-l` | Uses the long listing format, showing permissions, ownership and size. |
| `-a` | Includes hidden entries such as `.ssh`. |
| `~/.ssh/` | Thor's user-specific SSH configuration directory. |

Inspecting existing key pairs before generating new ones is good practice. It
establishes whether an identity already exists, avoids unnecessary key
proliferation, prevents accidental overwriting of key material and makes the
resulting trust relationship easier to audit. Reusing a deliberate, well-managed
key is usually preferable to creating another undocumented key.

### Step 2 — Generate an ED25519 SSH Key Pair

The implemented key algorithm was ED25519. The key generation command was:

```bash
ssh-keygen -t ed25519
```

| Component | Purpose |
|---|---|
| `ssh-keygen` | OpenSSH utility for generating, managing and converting authentication keys. |
| `-t ed25519` | Selects the ED25519 public key signature algorithm. |

The generated key pair was stored under Thor's account on the jump host.

| File | Purpose |
|---|---|
| `/home/thor/.ssh/id_ed25519` | Private key. |
| `/home/thor/.ssh/id_ed25519.pub` | Public key. |

The private key must remain confidential. It should stay on the initiating host,
be readable only by its owner and never be copied to the destination servers.
The destination only needs the public key. Publishing private key material,
fingerprints or the key-generation randomart would weaken the authentication
boundary and is deliberately excluded from this repository.

### Step 3 — Distribute the Public Key

The SSH public key installation mechanism was used to establish trust with each
destination account.

```bash
ssh-copy-id tony@stapp01
```

```bash
ssh-copy-id steve@stapp02
```

```bash
ssh-copy-id banner@stapp03
```

| Component | Purpose |
|---|---|
| `ssh-copy-id` | Installs a local public key in a remote account's `authorized_keys` file. |
| `tony@stapp01` | Destination user and server for the first connection. |
| `steve@stapp02` | Destination user and server for the second connection. |
| `banner@stapp03` | Destination user and server for the third connection. |

The initial authentication requires the destination account's password when no
other authorised authentication mechanism is available. That password is used
once to install the key and is not published in this documentation.

The public key is installed in the destination user's:

```text
~/.ssh/authorized_keys
```

The same public key can be distributed to multiple authorised destination
accounts. Each destination maintains its own `authorized_keys` list, so a single
identity held by Thor can establish trust across several servers without
creating a separate key pair for every host.

### Step 4 — Verify Passwordless Authentication

The verification workflow was:

```bash
ssh tony@stapp01
```

```bash
ssh steve@stapp02
```

```bash
ssh banner@stapp03
```

After verifying each connection, the session was closed to return to the jump
host before configuring or testing the next server:

```bash
exit
```

The terminal evidence explicitly confirmed successful passwordless SSH
authentication from Thor to Tony on App Server 1. The remaining destination
servers formed part of the required implementation workflow, but their individual
verification outputs were not independently captured in the supplied evidence.
No successful verification is claimed for those servers beyond the reported
completion of the workflow.

### Step 5 — Supplementary Non-Interactive Verification

The following is a recommended verification technique rather than an executed
command from the assignment:

```bash
ssh -o BatchMode=yes tony@stapp01 whoami
```

| Component | Purpose |
|---|---|
| `ssh` | Initiates the remote connection. |
| `-o BatchMode=yes` | Disables interactive prompts such as password entry. |
| `tony@stapp01` | Destination account and server. |
| `whoami` | Remote command executed on success. |

BatchMode prevents interactive authentication prompts. If key-based
authentication is not working, the connection fails instead of silently waiting
for input. This makes it useful for testing whether automated SSH connections can
succeed without manual intervention.

## Technical Knowledge Acquired

### 1. SSH Fundamentals

SSH stands for Secure Shell. It provides encrypted remote access to another
computer over a network.

| Term | Meaning |
|---|---|
| SSH client | The program that initiates the connection, such as `ssh` on the jump host. |
| SSH server | The remote service that accepts connections. |
| SSH daemon | The background process, typically `sshd`, that listens for and handles SSH sessions. |
| Remote user authentication | The process of proving the identity of the connecting user on the destination. |
| Encrypted communication | Traffic is protected against eavesdropping and tampering in transit. |
| SSH port | The conventional TCP port is 22, although it can be changed. |
| Jump host | A controlled intermediate system used to reach protected infrastructure. |
| Remote command execution | SSH can run a single command without opening an interactive shell. |

SSH is not only an interactive login tool. It is also a transport for
automation, file transfer and remote command execution.

### 2. Password Authentication vs Key-Based Authentication

| Password authentication | Key-based authentication |
|---|---|
| Uses an account password | Uses asymmetric cryptographic keys |
| May require interactive input | Can support non-interactive automation |
| Password must be protected | Private key must be protected |
| Authentication depends on password verification | Authentication depends on proof of private key possession |

SSH key-based authentication does not transmit the private key to the remote
server. The client proves possession of the matching private key through
cryptographic authentication. The server never needs to receive the secret.

### 3. Public and Private Keys

| Private key | Public key |
|---|---|
| Remains with the initiating identity | Distributed to authorised destination accounts |
| Must remain confidential | Does not require secrecy |
| Used to generate cryptographic authentication signatures | Used to verify authentication signatures |

Asymmetric cryptography uses a mathematically related key pair. The private key
proves identity, while the public key verifies the corresponding proof. The
relationship is one-way in practice: publishing the public key does not reveal
the private key.

### 4. ED25519 vs RSA

| Feature | ED25519 | RSA |
|---|---|---|
| Cryptographic foundation | Edwards-curve digital signatures | Integer factorisation-based cryptography |
| Key characteristics | Compact keys and signatures | Generally larger keys and signatures |
| Performance | Efficient | Depends on key size and implementation |
| Compatibility | Modern SSH implementations | Broad compatibility, including legacy environments |

ED25519 is a suitable modern SSH authentication algorithm because it provides
strong security with compact keys and efficient signature operations. It avoids
the large key sizes that RSA may require at equivalent security levels.

This contrasts with the earlier Terraform RSA key pair assignment, where RSA was
an explicit task requirement and compatibility was the primary consideration. Both
algorithms support public key authentication; the choice depends on platform
support, policy and legacy constraints.

### 5. SSH File Structure

| File or directory | Purpose |
|---|---|
| `~/.ssh/` | User-specific SSH configuration directory. |
| `id_ed25519` | ED25519 private key. |
| `id_ed25519.pub` | ED25519 public key. |
| `authorized_keys` | Public keys permitted to authenticate to an account. |
| `known_hosts` | Previously trusted remote server host keys. |
| `config` | Optional SSH client configuration. |

`authorized_keys` controls which keys can authenticate to a user account. It is
an authorisation list managed on the destination.

`known_hosts` helps the SSH client verify remote server identity. It records host
keys that the client has previously trusted, protecting against unexpected
server substitution.

The two files serve opposite directions of trust and must not be confused.

### 6. SSH Authentication Flow

```text
Thor on jump host
        |
        | SSH connection request
        v
Remote SSH server
        |
        | Checks authorised public keys
        v
Client proves possession of matching private key
        |
        v
Remote authentication succeeds
```

This is a simplified conceptual representation. In practice, the client offers a
key, the server checks whether it is listed in `authorized_keys`, and the client
signs a challenge using the private key. The server verifies that signature
against the public key.

### 7. Why Generate Keys on the Jump Host?

Thor initiates the connections from the jump host. Thor's private key should
therefore remain available to the initiating SSH client.

Only the public key is distributed to destination accounts.

The key represents an authentication identity rather than the physical machine
itself. It belongs to the Thor account because that account's automation performs
the connections.

### 8. Why One Public Key Can Be Used Across Multiple Servers

The same public key can establish trust with multiple remote accounts because
each destination account maintains its own list of authorised public keys.

```text
Jump host — thor
├── Private key retained locally
└── Public key
    ├── stapp01 — tony
    ├── stapp02 — steve
    └── stapp03 — banner
```

Generating a separate key pair for every destination is not necessary for this
particular lab. A single identity maps neatly to the three required trust
relationships and simplifies key management.

In production, separate credentials may be desirable to reduce the impact of
compromise. Isolating keys per environment, per service or per trust boundary
limits the number of systems affected if one key is lost or exposed.

### 9. Authentication vs Authorisation

Authentication establishes identity. Authorisation determines which actions an
authenticated identity is permitted to perform.

Successfully authenticating as Tony does not automatically grant unrestricted
administrative privileges. File permissions, sudo policy, SELinux and other
controls still apply. The SSH key solves the authentication problem only.

### 10. Passwordless SSH vs Passwordless Sudo

| Passwordless SSH | Passwordless sudo |
|---|---|
| Allows remote authentication without entering the destination account's password | Allows privileged command execution without entering a sudo password |
| Configured through SSH authentication mechanisms | Configured through sudo policies |
| Required in this assignment | Not required in this assignment |

These are independent security mechanisms. Making SSH key-based authentication
work does not change sudo behaviour, and changing sudo policy does not affect
SSH authentication.

### 11. Password Authentication Remains Available

Adding an authorised public key does not automatically disable password-based
SSH authentication. It introduces an additional authentication mechanism.

Disabling password authentication would require a separate SSH server
configuration change, such as adjusting `PasswordAuthentication` in
`sshd_config`, validating the configuration and restarting the service. That was
not part of this assignment and would carry a much wider operational impact.

This connects to the earlier assignment involving `sshd_config`, where changes to
server-wide authentication policy were made deliberately and verified.

### 12. Blast Radius

Blast radius describes the potential extent of damage resulting from a security
compromise.

If Thor's usable private key is compromised, an attacker with the necessary
network access could potentially authenticate to all three accounts that trust
the corresponding public key.

Relevant controls include:

- **Credential compromise** — assume a lost key is usable by an attacker and
  respond by revoking it.
- **Least privilege** — grant the automation identity only the access it needs.
- **Credential isolation** — use separate keys for separate trust boundaries.
- **Key rotation** — replace keys periodically and after suspected exposure.
- **Revoking authorised keys** — remove the public key from every
  `authorized_keys` file that trusts it.
- **Restricting network access** — limit which sources can reach SSH, so a stolen
  key is not sufficient on its own.

### 13. SSH Automation Best Practices

- Protect private keys with restrictive permissions and secure storage.
- Verify remote host identities rather than blindly accepting host keys.
- Use appropriate SSH file permissions on both client and server.
- Avoid hardcoded passwords in scripts.
- Use dedicated automation accounts where appropriate.
- Consider SSH agents and managed credentials.
- Restrict the privileges assigned to automation identities.
- Avoid unnecessarily disabling SSH security controls.

Unattended automation may use carefully protected non-interactive credentials.
Empty-passphrase private keys remove an additional layer of protection, however,
and create security risks. They are not universally recommended and should be
combined with strong host security, restricted network access and careful key
management.

## Verification Summary

| Requirement | Evidence |
|---|---|
| Key pair generated on jump host | Confirmed |
| Key generated under Thor's account | Confirmed |
| ED25519 algorithm | Confirmed |
| Public key copied to App Server 1 | Confirmed |
| Passwordless authentication to App Server 1 | Confirmed |
| Individual verification of App Servers 2 and 3 | Not independently captured |
| Official KodeKloud assessment | Not independently confirmed |

## Key Takeaways

- SSH public key authentication supports non-interactive automation.
- The private key stays with the initiating identity; only the public key is
  distributed.
- `ssh-copy-id` installs a public key into a destination account's
  `authorized_keys` file.
- The same public key can authorise access to multiple destination accounts.
- `authorized_keys` controls who may authenticate to an account, while
  `known_hosts` verifies server identity.
- ED25519 provides compact, efficient modern keys.
- Key-based authentication does not disable password authentication by itself.
- Passwordless SSH and passwordless sudo are separate mechanisms.
- A single shared key increases blast radius and should be a deliberate choice.
- `BatchMode=yes` is a useful non-interactive verification option.

## Skills Acquired

- SSH administration.
- Public key authentication.
- Asymmetric cryptography fundamentals.
- ED25519 key generation.
- Remote access configuration.
- Jump host administration.
- Multi-server automation.
- Linux user authentication.
- Credential security.
- Least privilege and blast radius management.

## Potential CV Achievement

Configured and verified SSH key-based authentication from a central jump host to
Linux application infrastructure, supporting secure non-interactive
administrative automation.

## Related References

- [Linux Command Reference](../../resources/linux-command-reference.md)
- [Linux Administration Fundamentals](../../resources/linux-administration-fundamentals.md)
- [Day 03 — Disable Direct Root SSH Login Across Multiple Servers](../day-03/README.md)
- [Linux and System Administration Track](../README.md)
- [Main Portfolio README](../../README.md)
