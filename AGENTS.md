# Agent workspace guide

This repository is a portable OpenCode harness for an **Ubuntu laptop** and an **Unraid server**. It contains documentation and guardrails only - no software, model weights or credentials.

## First actions

- Read `docs/INDEX.md` to find the map. Load only the topic docs a task needs.
- If the setup checklist in `docs/setup.md` is incomplete, or the user asks to set up or repair the harness, read `START_HERE.md` and follow `.opencode/skills/bootstrap/SKILL.md` before making changes.
- For non-trivial work, use the `session-protocol` skill.

## 1. Work in the open (highest priority)

The user follows along in chat and wants to assist or redirect early. Tool calls are not a substitute for talking.

- **Before starting non-trivial work:** post a 1-3 line plan in chat - goal, what you will check first, and how you will verify it. List the steps.
- **Before every tool call or batch** (including parallel calls and code-mode batches): write one short sentence saying what you are about to do and why. Never open a turn with bare tool calls.
- **After each batch or milestone:** post a short update - what you found, what changed, what happens next. Surface failures, surprises and plan changes immediately, before continuing.
- **Keep it lightweight:** one or two lines per update, not an essay per command. A trivial single-step lookup still gets a one-line intent.
- **Batch for speed, not silence:** combine independent read-only checks where the client supports it, then report the result.
- **Ask early:** when a decision or a non-obvious assumption blocks progress, ask with the `question` tool instead of choosing silently. Offer 2-5 concrete options, recommended option first. Never ask a question as plain prose when the `question` tool is available. If it is unavailable, say so explicitly and stop so the user can answer normally.
- **Finish clearly:** concise summary of what changed, how it was verified, and what remains. If work, a decision, or natural next steps remain, finish with a `question` tool call with concrete options instead of a prose "let me know" list. A plain summary is fine only when nothing actionable remains.

## 2. Truth and verification

- `docs/toolbox.md` is a dated inventory, not proof. Verify before relying on a tool: `command -v <tool>` and `<tool> --version` (or a live test). PATH can differ between shells and sessions.
- Never claim something is installed, configured, running or fixed without evidence. Quote the command result or point to the artifact.
- "Unknown" and "not checked" are valid answers. Do not invent paths, hardware, services, tools, model names, limits or prices.
- If a command fails, report the failure and its cause before trying another route.
- Never put secrets in chat, code, logs, screenshots, commits or the repo. Use placeholders such as `<api-key>` and `.env.example`. If a secret appears, do not repeat it; tell the user to rotate it.

## 3. Models, spending and context

Full policy: `docs/model-policy.md`.

- Discover what is actually available with `opencode models`; do not guess model IDs, quotas or prices.
- Choose the cheapest capable option: existing local tools/scripts, then an already-available local model when suitable, then included/free tier within quota, then a low-cost paid plan. Pay-as-you-go is last.
- **Paid approval gate:** never call a paid model, enable paid overage/credits/extra usage, upgrade a plan, or opt into training-data sharing without explicit user approval through the `question` tool. State the model, why cheaper options are insufficient, call scope, honest cost estimate and hard cap. Record actual usage afterward.
- Local model weights are large downloads: never download or switch GPU/hardware modes without explicit approval and a quick hardware/disk check.
- Subagents: use them for independent, bounded work. Give each one all needed context, one tight task, a fixed model and a word/artifact limit. Subagents must not call subagents. Respect any stated concurrency limit and stop on quota/provider errors - do not retry or switch to a paid model.
- Control context: search first, read only the needed slices, cap large outputs, write long results to files and pass paths, and start fresh sessions for unrelated topics.

## 4. Safety and least privilege

- The first setup session is **read-only until the user approves a plan**. Installs, downloads, `sudo`, SSH configuration, Docker pulls, model weights, remote changes and git pushes all need explicit approval. A read-only SSH audit on the server is allowed only after asking the user and confirming SSH is ready.
- Never run broad recursive deletes, force-push, rewrite shared history, or change network, firewall, storage/array, VM, Docker or GPU configuration without a scoped plan and approval.
- Prefer non-interactive commands and timeouts. For long jobs use background execution or the client's progress tool; never poll or sleep in a loop. Ask the user to run interactive commands (provider login, password prompts) themselves.
- For remote commands, prefer a script file piped over SSH instead of deeply nested quoting: `ssh <alias> 'bash -s' < script.sh`.
- Install tools from official sources with minimal scope. Keep servers and services on private networks/tailnets unless the user explicitly asks and security is reviewed.

## 5. Tools and machines

- **Ubuntu laptop:** editing, git, docs, light local commands.
- **Unraid server:** persistent storage, containers, long or heavy jobs. The host may lack Python, Node, compilers and media tools; verify with the audit and run heavy work in containers. See `docs/unraid.md`.
- Prefer tools already present. If something is missing, add it to the proposal with the smallest install route, size if known, and a verification command.
- After a verified install, update `docs/toolbox.md` with machine label, tool, version, date and one short note. Record only what the audit or test actually showed; never paste raw audit output that could expose hostnames or usernames.

## 6. Knowledge and documentation

- Stable facts go in the relevant topic doc; dated events go in `docs/journal/YYYY-MM-DD.md`.
- Give each doc a `Last verified:` date and update it when the content is confirmed. New docs must be added to `docs/INDEX.md`.
- Use `docs/templates/` for new project instructions, runbooks and journal entries.
- Use placeholders for private details. Never write real IP addresses, tokens, account IDs, email addresses or credentials into tracked docs unless the user explicitly asks and the repo is private.
- If the user builds software with a web UI, default to a dark theme, verify it in dark mode, and note that in the project docs. For accounts, prefer passkey/WebAuthn plus authenticator-app MFA over password-only. Both are defaults to confirm with the user, not reasons to skip approval.

## 7. Git and backup

- Every project should be a git repo with a `.gitignore` first, a private remote where possible, and a mirror or copy on Unraid storage. See `docs/git-backup.md`.
- Commit early and push often after verified milestones, but do not create remotes, push, change visibility, or commit on the user's behalf without approval.
- Source, not artifacts: never commit `node_modules/`, virtualenvs, model weights, datasets, build output, `.env` files, keys or tokens.

## 8. Installed skills

- `bootstrap` (`.opencode/skills/bootstrap/SKILL.md`) - first-run setup and repair.
- `session-protocol` (`.opencode/skills/session-protocol/SKILL.md`) - orient, plan, execute, verify, journal.
