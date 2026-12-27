# Security and secrets

Last verified: 2026-12-26

The harness is meant to be shareable and safe to commit. Treat every file in the repo as public forever unless you have checked the history and confirmed the remote is private.

## Secrets never belong in the repo

Never commit or paste into chat:

- API keys, access tokens, passwords, recovery codes, OAuth secrets or cookies;
- private SSH keys or any `*.pem`, `*.key`, `*.p12`, `*.pfx` file;
- `.env` files, `secrets.*` files, provider auth stores or session exports;
- real customer data or personal documents.

Use placeholders such as `<api-key>` or `<unraid-lan-ip>`, plus `.env.example` for variable names. The repo `.gitignore` blocks common cases, but it is a safety net, not permission to be careless.

If a secret is exposed (even in a local commit or a tool log):

1. Do not repeat it or paste it into another tool.
2. Tell the user to revoke/rotate it immediately.
3. Remove it from tracked files and history before pushing; assume anything committed is compromised even if the commit is later deleted. A history rewrite needs explicit approval.

## Shell and agent safety

- The setup agent runs **read-only audits first**. Installs, downloads, `sudo`, Docker pulls, SSH config changes, model weights, remote edits and git pushes need explicit approval.
- Do not run untrusted install scripts from a URL unless the user approves the exact command and source. Review installers when practical; official documentation and package managers are preferred.
- Avoid broad deletes, force-pushes, shared-history rewrites and changes to network, firewall, storage/array, VM, Docker or GPU state without a scoped plan and approval.
- Prefer non-interactive commands with timeouts and no secret values in command lines (they can leak into shell history and process lists). Use environment variables or interactive auth flows.
- Third-party MCP servers and plugins are code with the same access as your agent. Add only from a source you trust, prefer minimal permissions, and never hard-code tokens in config or repo files.

## SSH to the Unraid server

- Use a dedicated ed25519 key with a passphrase where practical. Only the public key goes to Unraid. Never copy the private key to the server, flash drive, or repo.
- On Unraid, `root` can do almost anything. A key for `root` should be protected like a root password; use a non-root account if your setup supports it and the agent does not need privileged actions.
- Connect once interactively to verify the host-key fingerprint before using `BatchMode=yes`. Never set `StrictHostKeyChecking=no` just to make automation pass.
- Do not expose SSH, OpenCode server, model servers or dashboards directly to the internet. Use LAN plus a VPN/tailnet when away from home; put only authenticated, TLS-protected services behind a reverse proxy if remote access is truly needed.
- Keep secrets for server-side services in persistent appdata files with restrictive permissions (not in the repo, not on `/boot`).

## Repositories and visibility

- New repos are **private by default**. Make a repo public only after reviewing the full tree and commit history for secrets and personal data.
- Review `git diff --cached` and run a secret scan before every push. Do not rely on `.gitignore` alone.
- Back up source to a private remote and mirror important repos to Unraid storage. See [git-backup.md](git-backup.md).
- Do not commit generated artifacts, model weights, datasets, `node_modules/`, virtualenvs or logs with environment data.

## Accounts and sign-in defaults for apps you build

When you create or configure a web app yourself, prefer:

- **Passkey / WebAuthn** as the primary factor where the app supports it, plus authenticator-app TOTP as a fallback. Passkeys need a real browser and trusted HTTPS (Let's Encrypt or your own trusted CA).
- No password-only admin account when a second factor is available. The first login should enroll the second factor.
- Secrets stored in a password manager; separate accounts per service where practical.
- Service names via local DNS and a reverse proxy with TLS if the app is used beyond one machine, rather than exposing raw ports publicly.

These are defaults to confirm with the user, not a reason to change account settings without approval.

## Backups

- A backup you have not restored from is only a hope. Periodically test restoring one important repo/file from the remote and from the Unraid copy.
- Keep credentials for backups in a password manager, not in repo docs. This starter intentionally contains no credentials.
