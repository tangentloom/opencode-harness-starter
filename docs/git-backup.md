# Git and backup - never lose source

Last verified: 2026-12-26

Rule of thumb: every project gets a git repo with a `.gitignore` **first**, a **private** remote (GitHub/GitLab/self-hosted), and a copy or mirror on Unraid storage. Uncommitted work that exists in one place is one disk failure from gone.

## New or unversioned project

Do this before writing much code. Ask the user before creating an external repo or pushing.

1. **Add `.gitignore` first.** Start from this repo's `.gitignore` and include the project's toolchain (`.venv/`, `node_modules/`, build output, caches, databases, model weights, datasets). Add secrets patterns: `.env`, `.env.*`, `*.key`, `*.pem`, tokens/config with credentials.
2. **Initialize and commit locally:**

   ```bash
   git init -b main
   git add -A
   git status
   git diff --cached
   git commit -m "Initial commit"
   ```

   Read the staged diff before committing. If a secret appears, remove it before commit and rotate it if it was ever exposed.

3. **Create a private remote.** With GitHub CLI (interactive login handled by the user), one option is:

   ```bash
   gh repo create <name> --private --source . --remote origin --push
   ```

   Or create the private repo in the web UI and add the remote manually. Never choose public without the user's explicit OK after a full history check.

4. **Put a second copy on Unraid storage.** Pick one of these:

   - **Clone the private remote on Unraid** (needs repository access from the server; a read-only deploy key is usually enough):

     ```bash
     ssh unraid 'mkdir -p /mnt/user/backups/projects && git clone <private-remote-url> /mnt/user/backups/projects/<name>'
     ```

     Refresh later with `git -C /mnt/user/backups/projects/<name> pull --ff-only`.

   - **Offline git bundle** (no credentials stored on the server; good for periodic snapshots):

     ```bash
     mkdir -p ~/backups
     git bundle create ~/backups/<name>-YYYY-MM-DD.bundle --all
     ssh unraid 'mkdir -p /mnt/user/backups/projects'
     scp ~/backups/<name>-YYYY-MM-DD.bundle unraid:/mnt/user/backups/projects/
     ```

     Create a new dated bundle after important milestones; copy older bundles off if you want history.

5. Record the project and its backup location in your project notes (or a short `docs/projects.md` if you add one).

## Existing repo

- Before starting work: `git pull --ff-only` on the checkout you are about to edit.
- Commit early, push after tests pass and secrets are excluded.
- Use a branch for risky or large work; keep `main` working.
- Review `git diff --cached` before each commit.
- Back up the repo to the private remote and keep a periodic copy on Unraid as above.

## Restoring

```bash
# From the private remote
git clone <private-remote-url> <folder>

# From the Unraid clone
git clone /mnt/user/backups/projects/<name> <folder>

# From a bundle
git clone /mnt/user/backups/projects/<name>-YYYY-MM-DD.bundle <folder>
```

Verify the restored project actually builds/tests. A backup is only useful if it restores.

## Keeping secrets out

Never commit:

- `.env` / `.env.*` (commit `.env.example` with placeholder names only);
- `*.key`, `*.pem`, `*.p12`, `*.pfx`, certificates/certificate signing requests;
- `auth.json`, provider tokens, SSH keys, password-manager exports, cookies;
- `secrets.*`, credential vaults, local `*.local.md` access notes;
- databases or logs that may contain user data or tokens.

`.gitignore` helps, but stage and review explicitly. If a secret slips into a commit:

1. **Rotate the secret first** (API key, token, password). Assume anything ever committed is compromised.
2. Remove it from all tracked files. If it is in history, rewrite history with a tool such as `git filter-repo` - only with explicit approval and coordination with anyone who cloned the repo.
3. Force-push only after approval; have collaborators re-clone. Do not just delete the file in a new commit and call it fixed.

## Rules for setup and worker agents

- Do not create remotes, push, change a repo's visibility, rewrite history or delete branches without explicit approval from the user.
- Do not commit secrets, model weights, `node_modules`, virtualenvs, build outputs or large binaries.
- The Unraid harness copy itself should be a git clone in persistent storage (for example `/mnt/user/appdata/opencode-harness`), updated with `git pull --ff-only` after you review changes.
- Prefer private remotes. A public repo requires a full history check for secrets and personal data first.
