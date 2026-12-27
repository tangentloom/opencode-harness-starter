# Start here

Last verified: 2026-12-26

This is the first-run entry point for **you and your OpenCode agent**. The agent procedure lives in [`.opencode/skills/bootstrap/SKILL.md`](.opencode/skills/bootstrap/SKILL.md); this page gives you the prompt to start it.

## Before your first session

1. Install OpenCode on your **Ubuntu laptop** and sign in to a provider - see [`docs/setup.md`](docs/setup.md) steps 1-2.
2. Clone or unzip this starter to `~/opencode-harness` on the laptop.
3. Optional but recommended: set up SSH key access to your **Unraid server** with the alias `unraid` - see [`docs/setup.md`](docs/setup.md) step 4 and [`docs/unraid.md`](docs/unraid.md).
4. Start OpenCode **from inside the repo** so `AGENTS.md`, `opencode.jsonc` and `.opencode/skills/` are discovered:

   ```bash
   cd ~/opencode-harness
   opencode
   ```

## Copy-paste prompt for the first session

Paste this as your first message:

```text
You are my setup agent for this portable OpenCode harness. Work from this repository root and follow AGENTS.md, START_HERE.md, the bootstrap skill in .opencode/skills/bootstrap/SKILL.md, and docs/INDEX.md.

Run my first-run setup using the bootstrap skill:

1. Interview me first using the question tool. Do not guess my hardware, paths, provider, budget, accounts, or SSH access.
2. Run only read-only audits and show me the results. Do not install, download, edit files, use sudo, or change configuration or server state yet. If my SSH alias is already working, ask me before running the read-only audit on Unraid.
3. Propose the smallest plan that gets a safe baseline working. For every change include the exact command, what it changes, the risk, and how you will verify it. Ask for my approval before each phase that changes anything.
4. After approval, execute one phase at a time, verify with real command output, and update only the checklist, inventory and journal in docs/ with confirmed facts. Use dates and sanitized placeholders; never put secrets, tokens, private hostnames or IP addresses in the repo.
5. Finish with: what is working now (with evidence), what is still missing or skipped, and the single smallest next step.

Never ask me to paste an API key, password, private key or recovery code into chat. Never use a paid model, paid overage/credit, or training-data-sharing option without my explicit approval. If something is blocked or unclear, stop and ask.
```

## What to expect

The first session should be mostly **questions, checks, and a short plan** - not a pile of installs. It should produce:

- a read-only audit of the Ubuntu laptop, plus Unraid if SSH is already working;
- a prioritized list of missing tools and why each one matters;
- a model choice and spending cap that you approve;
- updates to `docs/setup.md`, `docs/toolbox.md` and `docs/journal/YYYY-MM-DD.md`;
- a clean `git diff` with no secrets.

## After the first session

Review the diff, then commit when you are happy:

```bash
git status
git diff -- docs/
git add docs/
git commit -m "Record verified first-run setup"
```

Later sessions can simply describe the task. For non-trivial work, the `session-protocol` skill keeps the same rhythm: orient, plan, narrate, execute, verify, journal.
