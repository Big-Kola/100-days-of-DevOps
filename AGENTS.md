# Repository Documentation Standards

This file records the conventions used to document assignments in this
repository. It exists so that future additions remain consistent, accurate and
safe to publish.

## Purpose

The repository is a professional learning portfolio and a technical revision
resource. Documentation should explain the business problem, the implementation,
the underlying concepts and the verification evidence rather than merely listing
commands.

All work is hands-on training in simulated lab environments. It must not be
described as professional employment or production experience.

## Language and Style

- Use professional British English.
- Prefer clear, direct explanations over conversational commentary.
- Explain commands and their individual arguments.
- Use tables for comparisons, command options and configuration summaries.
- Use fenced code blocks with an appropriate language identifier where possible.
- Use relative Markdown links between related assignments and reference pages.
- Avoid emojis unless explicitly requested.

## Directory Structure

```text
100-days-of-DevOps/
├── README.md
├── AGENTS.md
├── linux-devops/
│   ├── README.md
│   └── day-NN/
│       └── README.md
├── aws/
│   ├── README.md
│   └── day-NN/
│       └── README.md
├── terraform/
│   ├── README.md
│   └── day-NN/
│       ├── README.md
│       └── main.tf
└── resources/
```

- Use zero-padded two-digit day directories such as `day-06`.
- Do not create duplicate directories for an existing assignment.
- Keep executable configuration files beside the assignment README where they are
  safe to publish.
- Update the root README and the relevant track README whenever an assignment is
  added.

## Assignment README Structure

Each assignment README should contain, in order:

1. Title with the day number and assignment name.
2. Metadata: date, learning platform, learning track and day.
3. Business scenario.
4. Task requirements.
5. Task interpretation.
6. Implementation, broken into numbered steps.
7. Technical concepts and knowledge gained.
8. Verification summary.
9. Key takeaways.
10. Skills acquired.
11. Potential CV achievement.
12. Related references.

Sections may be adapted when an assignment does not fit the structure, but the
overall pattern should remain recognisable.

## Evidence and Accuracy

- Preserve actual implemented configurations.
- Include verified terminal output where it is available.
- Distinguish actual implementation from supplementary technical examples.
- Distinguish user-reported completion from independently visible evidence.
- Do not fabricate assessment results.
- Do not claim that a command was captured when only its result was visible.
- Do not document failed commands, mistakes, unsuccessful attempts, assessment
  questions or conversational exchanges.
- Do not describe learning labs as professional employment.

## Status Meanings

- **Verified** — the configuration was confirmed by recorded terminal output or
  equivalent evidence.
- **Implemented** — the implementation is documented, but complete independent
  verification or the official assessment result was not available.

## Security

Never publish:

- AWS account identifiers or login URLs containing them.
- Temporary AWS credentials, access keys or tokens.
- SSH passwords or private keys.
- Actual public IP addresses or public DNS hostnames.
- Unredacted lab screenshots.
- Terraform state files, state backups or sensitive variable files.
- Terraform provider caches or confidential provider configurations.

Use illustrative identifiers and documentation address ranges in public
documentation. Preserve verified properties such as prefix lengths without
publishing the actual allocated address range.

Keep `.gitignore` rules current. Retain dependency lock files when appropriate,
but exclude state and secret-bearing files.

## Version Control

- Inspect `git status`, `git remote -v` and the current branch before committing.
- Stage only files related to the documentation being added or updated.
- Review staged changes before committing.
- Use a concise commit message that describes the documentation change.
- Do not force push, rewrite history or overwrite unrelated work.
- Commit and push only when explicitly authorised.
