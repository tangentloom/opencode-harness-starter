# OpenCode Harness Starter

Last verified: 2026-12-26

A small, portable starting workspace for agentic coding with [OpenCode](https://opencode.ai) on an **Ubuntu laptop + Unraid server**.

It gives the first agent session a map, working rules, and an approval-gated setup procedure. It deliberately ships **no tools, models, binaries, or credentials**: software lives on the machines, and this repo records what has actually been verified there.

## What is inside

| Path | Purpose |
|---|---|
| [`START_HERE.md`](START_HERE.md) | Copy-paste prompt for the first OpenCode session |
| [`AGENTS.md`](AGENTS.md) | Portable working agreement loaded by OpenCode in this repo |
| [`opencode.jsonc`](opencode.jsonc) | Loads `docs/INDEX.md` alongside `AGENTS.md` |
| [`docs/INDEX.md`](docs/INDEX.md) | Map of every document |
| [`docs/setup.md`](docs/setup.md) | Install, clone, SSH, audit and verification steps |
| [`docs/toolbox.md`](docs/toolbox.md) | Tool inventory contract, baseline map and verified-results table |
| [`docs/model-policy.md`](docs/model-policy.md) | Model choice, spending approval gate, subagents and context hygiene |
| [`docs/unraid.md`](docs/unraid.md) | What persists on Unraid, SSH access, containers and server-side options |
| [`.opencode/skills/`](.opencode/skills/) | Project skills: `bootstrap` and `session-protocol` |
| [`scripts/audit-environment.sh`](scripts/audit-environment.sh) | Read-only tool audit for Ubuntu or Unraid |
| [`docs/templates/`](docs/templates/) | Templates for project instructions, runbooks and journal entries |

## How it works

1. OpenCode runs on the **Ubuntu laptop** and can reach the **Unraid server** over SSH.
2. The harness is cloned to the laptop and, when useful, to persistent storage on Unraid.
3. The first session follows the `bootstrap` skill:
   - interview you before assuming anything;
   - run read-only audits on both machines;
   - propose a minimal plan with exact commands and verification;
   - ask for approval before installing or changing anything;
   - update the checklist and tool inventory with verified facts only.
4. `docs/toolbox.md` becomes your dated, local source of truth. It starts empty on purpose.

## Quick start

Prerequisites:

- OpenCode installed on Ubuntu and signed in to a provider (see [`docs/setup.md`](docs/setup.md)).
- Optional for the first session: working SSH key access to Unraid under an alias such as `unraid`.

```bash
# Clone or unzip the starter to a folder you will keep.
git clone <harness-repo-url> ~/opencode-harness
cd ~/opencode-harness

# Start OpenCode from the repo root, then paste the prompt from START_HERE.md.
opencode
```

If the repo is not on a Git remote yet, unzip the shared archive to `~/opencode-harness` instead.

## What "done" looks like after the first session

- The checklist in `docs/setup.md` is updated only where a command actually succeeded.
- `docs/toolbox.md` has dated, sanitized rows for verified tools on each machine.
- A default model and spending cap are recorded in `docs/setup.md`.
- `docs/journal/YYYY-MM-DD.md` records what changed, evidence, gotchas and next steps.
- No secrets, private keys, tokens, personal hostnames or IP addresses were added to the repo.

## Security

Never commit secrets or personal access details. See [`docs/security.md`](docs/security.md) and [`docs/git-backup.md`](docs/git-backup.md).

## License

MIT - see [`LICENSE`](LICENSE).
