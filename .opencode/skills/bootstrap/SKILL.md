---
name: bootstrap
description: First-run setup and repair for this portable OpenCode harness on an Ubuntu laptop and Unraid server - interview, read-only audits, approval-gated plan, verified inventory, journal. Use when docs/setup.md is not yet complete or the user asks to set up or repair the harness.
---

# Bootstrap - first-run setup

Set up a safe, honest baseline for this harness. The goal is **not** to install the most tools; it is to leave the user with a working OpenCode setup, an accurate inventory, and approval over every change.

## Hard rules

- Start read-only. Do not install, download models, edit files, use `sudo`, change SSH configuration, pull Docker images, or change server state until the user approves a written plan. A read-only audit over SSH is allowed only after the user says SSH is ready and agrees to it.
- Use the `question` tool for choices and approvals. Never ask for an API key, password, private key, recovery code or token in chat. If the user offers one, tell them to revoke/avoid pasting it and enter secrets directly in the provider's login flow.
- Never invent hardware, paths, SSH aliases, IP addresses, model IDs, prices, quotas or tool versions. Verify live or write "not checked".
- Follow `AGENTS.md` and `docs/model-policy.md` throughout. No paid model or overage without explicit approval.

## Phase 0 - Read first

Read these files before doing anything else:

- `START_HERE.md` (if present) and `docs/INDEX.md`
- `docs/setup.md` (the checklist is your source of state)
- `docs/toolbox.md`, `docs/model-policy.md`, `docs/unraid.md`, `docs/security.md`
- `docs/templates/journal-entry.md`

Then tell the user in one or two lines what you are about to check.

## Phase 1 - Interview

Ask one grouped `question` call (or a short sequence if the tool limits you) covering:

1. **Ubuntu laptop:** is OpenCode already installed and signed in? Is this the machine you are on?
2. **Unraid:** SSH alias to use (recommend `unraid`), whether key login already works, whether the harness should be copied to Unraid today, and the persistent array path (recommend `/mnt/user/appdata/opencode-harness`).
3. **Models and money:** provider/subscription already available, whether local models are wanted, and a monthly cap or "no paid calls without approval" rule.
4. **Tools:** whether the user wants only a minimal baseline (recommended) or specific extra capabilities.
5. **Git backup:** whether a private remote exists or is wanted later. Do not create remotes or push without approval.

If an answer is unknown, record it as unknown and continue with read-only checks. Do not fill gaps by guessing.

## Phase 2 - Read-only audit

Run these checks and show a compact summary to the user. Do not save secrets or raw hostnames into the repo.

1. **Local audit**

   ```bash
   bash scripts/audit-environment.sh ubuntu-laptop
   ```

2. **OpenCode status** (read-only; do not log in or change config)

   ```bash
   command -v opencode && opencode --version
   command -v opencode >/dev/null && opencode models | head -n 40
   ```

   If `opencode models` fails because authentication is missing, say so and treat it as a setup step, not a broken harness. Never loop or retry provider errors.

3. **Optional remote audit over SSH** - ask the user first whether SSH is already working and whether you may run the read-only audit on Unraid now. The audit does not need the repo to exist on Unraid.

   ```bash
   ssh -o BatchMode=yes -o ConnectTimeout=10 unraid 'bash -s -- unraid' < scripts/audit-environment.sh
   ```

   Replace `unraid` with the user's alias. If BatchMode fails because the host key is not known or a key is not installed, stop and ask the user to run `ssh unraid true` interactively and re-check with them; do not bypass host-key verification or prompt for a password in your shell. If the user declines or SSH is not ready, record Unraid as `not checked` and continue with the local setup.

4. Summarize in chat: machine labels, key tools present/missing, OpenCode state, SSH state as working / not working / not checked. Keep raw output in the session; do not commit it directly.

## Phase 3 - Plan and approval

Propose the **smallest** path from the audit to a working baseline. Group work by machine and by phase (for example: laptop OpenCode/auth, SSH, server copy, optional tools, optional local model, git backup).

For each item include:

- exact command(s) or a short script path;
- what it changes and where (system, user config, repo docs, server container);
- source of the installer (official docs/package manager) and approximate download size only if verified;
- risk and rollback;
- verification command.

Rules for the plan:

- **OpenCode:** if missing, use the installer in `docs/setup.md`; if the current official docs differ, say so and follow the official docs for the installed version. Verify with `opencode --version`.
- **Provider login:** interactive. Ask the user to run `opencode auth login` themselves and tell you when done. Verify with `opencode models`. Never request credentials.
- **Models:** choose a default from `opencode models` that fits the stated budget; record it and the paid-call cap in `docs/setup.md`. Model IDs and prices change, so do not copy stale examples. Local model weights are a separate approval item with a hardware/disk check first.
- **Tools:** prefer what is already present. On Ubuntu, propose the package manager or official installer with minimal scope. On Unraid, prefer Docker containers with persistent volumes for heavy tools, or persistent array installs; never put executables in `/boot` or rely on `/root` surviving reboot. Read `docs/unraid.md`.
- **Docs:** updating `docs/setup.md`, `docs/toolbox.md` and `docs/journal/` is expected after verification; it is not a reason to skip approval for the changes those docs describe.
- **Git:** do not create a remote, change visibility, commit or push without separate approval.

Ask for approval with the `question` tool. Offer concrete choices (for example: approve all listed items, approve only OpenCode/auth, select items, or stop). If the user approves only some items, execute only those.

## Phase 4 - Execute one phase at a time

Before each phase, narrate what you are about to do. After each phase, report what changed and verify it with the commands from the plan.

- Ask the user to run interactive commands (provider login, `sudo` prompts if they prefer, SSH password/host-key acceptance) and wait for their confirmation.
- Do not batch installs with unrelated configuration changes.
- If a command fails, stop that phase, report the error and cause, and ask how to proceed. Do not silently substitute a different provider, model, package or install method.
- No long silent waits: use background/progress facilities when available; never poll in a loop.

### Record only what you verified

Update `docs/setup.md`:

- Check a checklist box only when its verification succeeded on that machine.
- Fill "My setup record" fields with verified values (machine label, OpenCode version, chosen model, budget rule, SSH alias, array path if copied, remote status). Never write IP addresses, tokens or account secrets.

Update `docs/toolbox.md` under `## Verified inventory`:

- Replace the placeholder row once at least one check has succeeded.
- Add or update one row per verified tool:
  `| ubuntu-laptop | git | available | 2.x.y | YYYY-MM-DD | core |`
- Use machine labels (`ubuntu-laptop`, `unraid`) rather than real hostnames or usernames.
- For a tool the user explicitly declines, use `optional-skipped`; for a check that could not run, use `not-checked`. Never write `available` unless the command ran.
- If a tool is missing but needed, add it to the plan or the "Next" section - do not install it in the same step as recording it.

### Optional global instructions

If the user wants the working agreement outside this repo too, offer to merge `docs/templates/global-AGENTS.md` into `~/.config/opencode/AGENTS.md` (global). Back up any existing file and show the diff first; never overwrite silently.

## Phase 5 - Verify and close

1. Run a tiny end-to-end check from this repo with OpenCode available: the agent can read `docs/INDEX.md`, summarize the verified setup state, and show `git diff` of the docs it changed. If that already happened naturally during setup, say so rather than repeating it.
2. Write `docs/journal/YYYY-MM-DD.md` using `docs/templates/journal-entry.md`: done, decisions (models, budget rule, tools accepted/declined), gotchas, verification evidence, next steps. Never include secrets or private hostnames/IPs.
3. Run `git status --short` and `git diff -- docs/` and show the user the changed files. Do not commit or push unless the user approves; if they do, use a clear message such as `Record verified first-run setup`.
4. Finish with a short summary: working now (with evidence), not working/skipped, and the single smallest next step. Ask what they want to do next via the `question` tool if anything remains.
