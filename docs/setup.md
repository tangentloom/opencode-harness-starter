# Setup - Ubuntu laptop + Unraid server

Last verified: 2026-12-26 (procedure checked against current OpenCode docs; not yet run on your machines)

This guide gets you from a fresh OpenCode install to a working, audited harness. Run the first session with the prompt in [START_HERE.md](../START_HERE.md) and the agent will walk through this with you, asking before each change.

## First-run checklist

The setup agent checks an item only after its verification command actually succeeds.

- [ ] OpenCode installed on Ubuntu and `opencode --version` works
- [ ] Provider authenticated and `opencode models` lists at least one usable model
- [ ] Default model, budget rule and (optional) cheap/subagent model chosen and recorded below
- [ ] Harness at `~/opencode-harness` on Ubuntu
- [ ] SSH key login to Unraid works under alias `unraid` (or the chosen alias)
- [ ] Harness copied to persistent storage on Unraid, e.g. `/mnt/user/appdata/opencode-harness`
- [ ] Read-only audit run on Ubuntu and (if SSH works) Unraid
- [ ] `docs/toolbox.md` verified inventory updated
- [ ] Baseline tools installed or explicitly skipped
- [ ] First journal entry written in `docs/journal/YYYY-MM-DD.md`
- [ ] Optional: private Git remote and/or Unraid backup created

## My setup record

The setup agent fills this table from verified answers and commands. No secrets, IP addresses or account tokens.

| Field | Value |
|---|---|
| OpenCode runs on | Ubuntu laptop (planned) |
| OpenCode version | not checked |
| Default model | not chosen |
| Cheap / subagent model (optional) | not chosen |
| Provider or subscription | not chosen |
| Monthly cap / paid-call rule | No paid calls without approval; cap not set |
| Unraid SSH alias | `unraid` (planned) |
| Harness path on Ubuntu | `~/opencode-harness` |
| Harness path on Unraid | `/mnt/user/appdata/opencode-harness` (planned) |
| Git remote | not configured |

## 1. Install OpenCode on Ubuntu

Use the current official installer. As of the last verification of this guide, the v2 installer is:

```bash
curl -fsSL https://opencode.ai/v2/install | bash
opencode --version
```

If the command is not found, open a new terminal (the installer may update your shell PATH). If the official instructions at <https://opencode.ai/docs> differ, follow the current official instructions and note the change in the journal. Read the installer before piping it to a shell if you want to review what it runs.

## 2. Sign in to a provider and choose a model

This step is interactive and should be done by you, not with your key pasted into chat:

```bash
opencode auth login
opencode models
```

- `opencode auth login` opens the provider picker. Follow its prompts.
- `opencode models` lists the models OpenCode can currently use. If it is long, view a slice, for example `opencode models | head -n 40`.
- Check the provider's current pricing, limits and data-use terms before choosing. Do not rely on model IDs or prices written in this repo.
- Pick a default model and a spending rule that fits you, using [model-policy.md](model-policy.md). Record the choices in the table above.
- If you want a local model later, that is a separate, optional step with a hardware and disk check; nothing in the baseline requires it.

## 3. Put the harness on Ubuntu

Clone the shared repo, or unzip the shared archive, so the files sit directly in `~/opencode-harness` (with `AGENTS.md` at the top level):

```bash
git clone <harness-repo-url> ~/opencode-harness
cd ~/opencode-harness
```

If you received a ZIP instead of a repo URL, extract it and move the folder to `~/opencode-harness`. From here on, run OpenCode from that folder so `AGENTS.md`, `opencode.jsonc` and `.opencode/skills/` are discovered.

## 4. Set up SSH to Unraid

OpenCode runs on Ubuntu; the agent reaches Unraid through SSH. You only need this if you want the agent to work on the server. Skip it on day one if you prefer, and record SSH as not checked.

On Ubuntu:

```bash
# Create a key if you do not already have one, then show the public half.
test -f ~/.ssh/id_ed25519 || ssh-keygen -t ed25519 -C "opencode-laptop"
cat ~/.ssh/id_ed25519.pub
```

Add the **public** key to Unraid through its SSH settings or your usual persistent method. Never copy your private key to the server or into this repo.

Add an alias to `~/.ssh/config` (this file stays on your laptop, not in the repo):

```sshconfig
Host unraid
    HostName <unraid-lan-ip-or-hostname>
    User root
    IdentityFile ~/.ssh/id_ed25519
    IdentitiesOnly yes
```

Protect the file and test. The first interactive connection lets you confirm the server's host-key fingerprint:

```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/config
ssh unraid true
ssh -o BatchMode=yes unraid 'uname -srm'
```

If the last command prints the kernel line without asking for a password, key auth works. Use your own alias in place of `unraid` everywhere below if you choose a different name. More detail and caveats are in [unraid.md](unraid.md).

## 5. Put the harness on Unraid (persistent storage)

Run this from Ubuntu once SSH works, using the repo URL you were given:

```bash
ssh unraid 'mkdir -p /mnt/user/appdata && git clone <harness-repo-url> /mnt/user/appdata/opencode-harness'
```

If you only have a ZIP or local folder and no repo URL yet, copy the folder instead (keeping any `.git` directory if you already initialized one):

```bash
scp -r ~/opencode-harness unraid:/mnt/user/appdata/opencode-harness
```

Any persistent array path works; this guide uses `/mnt/user/appdata/opencode-harness`. Do **not** leave the only copy under `/root` or `/boot` - read [unraid.md](unraid.md) for why. If `git` is missing on the Unraid host, stop and let the setup agent propose a persistent install method; do not work around it by placing executables in `/boot`.

If the folder already exists and is a git clone, update it instead with `git -C /mnt/user/appdata/opencode-harness pull --ff-only`.

## 6. Run the read-only audits

The first session runs these checks with you. You can preview them from `~/opencode-harness` on Ubuntu (the setup agent should ask before the SSH line):

```bash
bash scripts/audit-environment.sh ubuntu-laptop
ssh -o BatchMode=yes unraid 'bash -s -- unraid' < scripts/audit-environment.sh
```

The second command streams the script over SSH; it reads the tools on Unraid and changes nothing. It works even if the repo is not cloned there yet. If SSH is not ready or you prefer not to use it yet, write `not checked` rather than guessing.

The script lists core tools, optional helpers and containers, with versions where available. It avoids hostnames, usernames and credential files, but still record only sanitized rows (machine label, tool, status, version, date, note) in [toolbox.md](toolbox.md), not raw output.

## 7. Run the first OpenCode session

```bash
cd ~/opencode-harness
opencode
```

Paste the prompt from [START_HERE.md](../START_HERE.md). The agent reads `.opencode/skills/bootstrap/SKILL.md`, interviews you, runs the audits itself, and asks for approval before any change. Keep its first pass read-only; it should end with a minimal plan, not surprise installs.

Good first-session outcomes:

- `docs/setup.md`: checklist and setup record updated with verified values.
- `docs/toolbox.md`: `## Verified inventory` populated with dated rows, or left empty with an honest note if nothing was checked.
- `docs/journal/YYYY-MM-DD.md`: what happened, evidence, what was skipped, next step.
- `git diff` limited to docs; no secrets, keys, IPs or personal account data.

## 8. Review and commit

```bash
git status
git diff -- docs/
git add docs/
git commit -m "Record verified first-run setup"
```

Only commit when you are happy with the diff. Publishing the repo or adding a private remote is covered in [git-backup.md](git-backup.md) and should be an explicit choice.

## Optional follow-ups (separate from the baseline)

- **Apply the working rules globally:** if you want the same behaviour in other folders, the setup agent can merge [templates/global-AGENTS.md](templates/global-AGENTS.md) into `~/.config/opencode/AGENTS.md`, backing up any existing file first. Keep repo-specific rules in the repo's `AGENTS.md`.
- **Small baseline tools:** the agent proposes only what your tasks need, with the install source and verification. Common Ubuntu helpers are in [toolbox.md](toolbox.md).
- **Local model on Unraid:** optional. Only after a hardware, disk and GPU-sharing check, with explicit approval for the download size and runtime. See [model-policy.md](model-policy.md) and [unraid.md](unraid.md).
- **Server-side OpenCode:** optional for always-on or mobile access. See the Docker option in [unraid.md](unraid.md). It is not needed to start.
- **Git backup:** private remote for this repo plus a mirror on Unraid storage. See [git-backup.md](git-backup.md).

## Troubleshooting

- **`opencode: command not found`** - open a new terminal; check the installer output/PATH. Do not continue until `opencode --version` works.
- **`opencode models` is empty or errors** - the provider is not authenticated or has no accessible models. Complete `opencode auth login` yourself and check the provider console.
- **SSH asks for a password or host-key confirmation in `BatchMode`** - connect once manually with `ssh unraid true`, confirm the fingerprint, ensure your public key is installed, then retry the BatchMode test. Never disable host-key checking to make it pass.
- **`permission denied` on Unraid paths** - the SSH user may not have write access to that share. Ask before changing ownership or permissions.
- **No `git` on Unraid** - use a persistent install route; do not rely on `/root` or `/boot`.
