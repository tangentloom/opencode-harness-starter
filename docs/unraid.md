# Unraid server notes

Last verified: 2026-12-26 (general Unraid behaviour; your persistence layout is not audited yet)

OpenCode runs on the **Ubuntu laptop** by default. The Unraid server is a companion machine for persistent files, containers, heavy jobs and optional local models. This page explains what survives a reboot and how to work on the server without fighting Unraid's layout.

## What persists on Unraid - check, don't assume

Unraid boots from a USB flash device mounted at `/boot`. The rest of the root filesystem is in RAM. In the usual configuration:

| Location | Survives reboot? | Notes |
|---|---|---|
| `/boot` (USB flash) | Yes | Persistent config, but normally mounted **noexec**. Never put executables or run scripts directly from it without a copy/bash invocation. |
| `/mnt/user/...` (array / cache shares) | Yes | Persistent data, appdata, backups and projects. Available once the array is started. |
| `/mnt/user/appdata/...` | Yes | Standard persistent location for service/container configuration and data. |
| `/root` and `/usr/local` on the host | Usually **no** | Part of the RAM root; changes are lost on reboot unless a plugin/boot script restores them. |
| Docker volumes/binds | Yes, if on array storage | Containers are disposable; data must live in a mounted persistent path. |

Verify on your own server before relying on it:

```bash
findmnt /
findmnt /boot
df -h /
```

If a path is not on `/mnt/user/...` (or another disk you confirmed), treat it as temporary. When in doubt, ask the setup agent to check and record the result in the journal.

## Recommended layout

| Thing | Ubuntu laptop | Unraid server |
|---|---|---|
| Harness/docs repo | `~/opencode-harness` | `/mnt/user/appdata/opencode-harness` |
| Projects | `~/projects/<name>` | `/mnt/user/<share>/projects/<name>` or another array path you choose |
| Agent config (if OpenCode runs on the server) | `~/.config/opencode` | `/mnt/user/appdata/opencode/config` |
| Agent data (if OpenCode runs on the server) | normal user data dir | `/mnt/user/appdata/opencode/data` |
| Backups | private remote | `/mnt/user/backups/...` |

The server paths above are recommendations; confirm them with the user. Never make the only copy of a working repo live under `/root` or `/boot`.

## Option A - OpenCode on Ubuntu, SSH to Unraid (recommended start)

This keeps the agent client, projects and git on the laptop while giving the agent controlled access to the server. It is the simplest setup and the one the bootstrap skill assumes.

1. On Ubuntu, create/use an SSH key (public half only goes to Unraid).
2. Add the public key to Unraid through its SSH settings or your persistent method.
3. Add an alias to `~/.ssh/config` on Ubuntu:

   ```sshconfig
   Host unraid
       HostName <unraid-lan-ip-or-hostname>
       User root
       IdentityFile ~/.ssh/id_ed25519
       IdentitiesOnly yes
   ```

4. Connect once manually (`ssh unraid true`) to confirm the host-key fingerprint. Then check non-interactive auth:

   ```bash
   ssh -o BatchMode=yes -o ConnectTimeout=10 unraid 'uname -srm'
   ```

From the harness repo on Ubuntu, run the read-only audit over SSH:

```bash
ssh -o BatchMode=yes unraid 'bash -s -- unraid' < scripts/audit-environment.sh
```

Pipe scripts over stdin for anything more complex than a single simple command. It avoids nested quoting problems and leaves no temporary script on the server:

```bash
ssh -o BatchMode=yes unraid 'bash -s -- <arg>' < scripts/your-script.sh
```

If a remote command needs a password or interactive prompt, run it yourself in a terminal; agents should use non-interactive flags and stop when auth fails.

### Clone the harness on Unraid

Once SSH works:

```bash
ssh -o BatchMode=yes unraid 'mkdir -p /mnt/user/appdata && git clone <harness-repo-url> /mnt/user/appdata/opencode-harness'
```

If `git` is missing on the Unraid host, ask the setup agent to propose a persistent install route. Do not work around it by putting executables in `/boot` or leaving the copy in `/root`.

## Unraid host vs containers

The Unraid host is **not a general build machine**. Many hosts lack Python, Node, compilers and media tools; run the audit before assuming anything.

- **Light host duties:** files, Docker, git (if installed persistently), SSH, simple shell scripts.
- **Heavy or unusual tools:** run in a container on Unraid with a persistent volume for data/models. Prefer a maintained image with a pinned tag, mount only what is needed, and avoid `--privileged` or mounting the Docker socket unless a task truly requires it and the user approves.
- **Example pattern** (only after the image is approved/pulled):

  ```bash
  docker run --rm -v "$PWD:/work" -w /work <image> <command>
  ```

  The container sees only `/work`; change into the data directory first or mount additional paths read-only where possible.
- **Never** run broad cleanups such as `docker system prune -a`, delete appdata, or change share/array/parity settings without explicit approval.

Common Ubuntu-side tools are listed in [toolbox.md](toolbox.md). Unraid-side gaps are filled in the verified inventory after the audit.

## Option B - OpenCode server on Unraid (optional, later)

Use this only if you want OpenCode always on, reachable from another device, or running long sessions on the server. It is not needed for the first setup.

### Docker (preferred server-side route)

Run the official OpenCode container image (check the current official image/tag and docs before pulling), with persistent bind mounts for:

- config: `/mnt/user/appdata/opencode/config`;
- session data: `/mnt/user/appdata/opencode/data`;
- workspace/projects: a persistent array path or named volumes;
- optionally this harness read-only if the container should read docs.

Keep it on the LAN or a private VPN/tailnet. If you expose it beyond localhost, put authentication and TLS in front of it (reverse proxy or a private network) - never a public unauthenticated port. Mount secrets through env files/appdata with restrictive permissions, not through the repo. Let the setup agent confirm the current server/auth flags from official docs before creating the container.

### Native host install (not recommended first)

If you must run the OpenCode binary directly on Unraid:

- install the binary and config under persistent array storage (for example `/mnt/user/appdata/opencode/bin`), not `/root`;
- never execute from `/boot` (noexec);
- add any PATH or startup hook to `/boot/config/go` only after backing it up and getting approval;
- verify after a reboot, not just in the current shell.

The agent must read the current installer options and Unraid boot hooks before editing anything at boot.

## Optional local models on Unraid

Local models can be useful for privacy, offline use or avoiding API costs, but they are not part of the baseline.

Before proposing one:

1. Check CPU, RAM, GPU/VRAM and free space on the persistent storage. Ask the user about any hardware sharing (VMs, other containers, single-consumer GPUs).
2. Propose the runtime (usually Docker), model/quantization, download size, memory needed and removal path.
3. Get explicit approval, then download to a persistent volume - never into git, `/root` or `/boot`.
4. Bind the model server to LAN/tailnet only, with authentication if available. Verify with a small smoke prompt.
5. Record what worked (or why it was declined) in [setup.md](setup.md) and the journal.

Do not switch GPU modes, stop VMs or reconfigure hardware automatically. One heavy consumer at a time is a good default unless the user has documented otherwise.

## Unraid change discipline for agents

Before any command that changes server state, explain the exact command, the blast radius and how to undo it, then ask for approval:

- Docker pulls, container creation/removal, image updates or restarts;
- changes to `/boot/config/*`, `/boot/config/go`, array/share settings, parity, spindown, VMs, network interfaces, firewall, SSH config or GPU binding;
- chown/chmod on shares, moving/deleting appdata, snapshots or backups;
- installing tools into the host root (which usually disappears at reboot) or adding plugins.

Read-only checks (`df`, `free`, `docker ps`, `findmnt`, `uname`, `command -v`, the audit script) do not need approval, but still narrate them.

## Backups

Keep the harness repo, project repos and important appdata backed up to both a private Git remote and array storage. See [git-backup.md](git-backup.md).
