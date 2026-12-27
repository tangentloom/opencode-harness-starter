# Documentation index

Last verified: 2026-12-26 (starter structure; not yet audited on your machines)

This is the map for the portable OpenCode harness. Only this index and `AGENTS.md` load into every session; read other docs on demand. Start with `START_HERE.md` if setup is incomplete.

## Start and setup

| Doc | What it covers |
|---|---|
| [START_HERE.md](../START_HERE.md) | Copy-paste prompt for the first OpenCode session |
| [setup.md](setup.md) | Install OpenCode, choose a model, clone on Ubuntu/Unraid, SSH, audit, verify, commit |
| [toolbox.md](toolbox.md) | Tool inventory contract, baseline capability map, verified-results table, install routes |
| [model-policy.md](model-policy.md) | Model tiers, paid-call approval gate, subagents, context hygiene, local model downloads |
| [unraid.md](unraid.md) | What persists on Unraid, SSH setup, Docker vs host installs, server-side OpenCode options |
| [security.md](security.md) | Secrets, SSH, repo visibility, MCP/tool safety, backups |
| [git-backup.md](git-backup.md) | Private remotes, Unraid mirror, clone/push/restore, leak response |

## Working with agents

| Doc | What it covers |
|---|---|
| [prompting.md](prompting.md) | How to ask for good work: request anatomy, skills, subagents, rhythm, context, anti-patterns |
| [AGENTS.md](../AGENTS.md) | Working agreement loaded automatically in this repo |
| [bootstrap skill](../.opencode/skills/bootstrap/SKILL.md) | First-run setup and repair workflow |
| [session-protocol skill](../.opencode/skills/session-protocol/SKILL.md) | Orient, plan, execute, verify, journal workflow |
| [project-AGENTS template](templates/project-AGENTS.md) | Starter instructions for a new project |
| [global-AGENTS template](templates/global-AGENTS.md) | Optional merge into `~/.config/opencode/AGENTS.md` |
| [runbook template](templates/runbook.md) | Repeatable procedure with verification and rollback |
| [journal-entry template](templates/journal-entry.md) | Daily record of done, decisions, gotchas, evidence, next |

## Workspace state

- **Setup status:** checkboxes and choices in [setup.md](setup.md) - updated only after verification.
- **Installed tools:** [toolbox.md](toolbox.md) - starts not audited, updated after each live check.
- **History:** append-only notes in [journal/](journal/README.md).

## Rules of the map

- Stable facts belong in topic docs; dated events and progress belong in `docs/journal/YYYY-MM-DD.md`.
- Every topic doc has a `Last verified:` line. If it has not been checked on your machines, say so. Templates use `YYYY-MM-DD` until filled in.
- Add every new doc to this index.
- Never commit secrets, private keys, tokens, real IP addresses or personal hostnames to tracked docs. Use placeholders.
- When a topic is not documented yet, create a concise doc from a template and link it here rather than leaving a large note in chat.
