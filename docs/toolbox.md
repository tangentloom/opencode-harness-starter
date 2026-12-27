# Toolbox - what is installed and where

Last verified: **not yet** - first-run audit pending for `ubuntu-laptop` and `unraid`

Agents lose turns guessing which machine has a tool. This page is the single map for tools on the Ubuntu laptop and the Unraid server.

It is a **dated snapshot, not a guarantee**: PATH differs between shells and sessions, and a fresh machine starts with nothing verified.

Before relying on a tool, check live:

```bash
command -v <tool> && <tool> --version    # some tools use -V or --help instead
```

## What this file is - and is not

- It is **not** a download bundle or an install manifest. The repo ships no binaries, models, containers or credentials.
- The **baseline map** below is a list of capabilities and likely install routes. It does not mean the tool is installed.
- The **verified inventory** at the bottom is populated only after a real check on that machine. It is empty until then.
- "missing" is a normal audit result. Propose an install with the exact command, size if known, and verification; do not install just because a row exists here.
- "not-checked" is never treated as available or missing.

## Agent contract

1. Read this file to find the likely machine and tool, then **live-check** it before use.
2. Do not install, pull, download, or change configuration without the user's explicit approval. See `docs/setup.md` and `.opencode/skills/bootstrap/SKILL.md`.
3. After an approved install, open a fresh shell (or `hash -r`) and verify the command and version. A command that only works in the installer's current shell is not yet verified for new sessions.
4. Record the result in `## Verified inventory` with today's date. Update an existing row instead of duplicating it.
5. Never paste raw audit output if it contains paths, usernames or hostnames. Record only the machine label, tool, status, version, date and a short note.
6. For Unraid persistence rules and container-first guidance, read [unraid.md](unraid.md). When in doubt, do less and ask.

## Baseline capability map

Machine labels are described below the table. "Ubuntu" means the laptop running OpenCode; "Unraid" means the server reached over SSH.

| Capability | Likely machine | Why / when | Check | Suggested route after approval |
|---|---|---|---|---|
| OpenCode CLI | Ubuntu (primary); Unraid optional | The agent client itself | `command -v opencode && opencode --version` | Official installer in [setup.md](setup.md); server-side option in [unraid.md](unraid.md) |
| Git | Ubuntu; Unraid if cloning there | Version control and backup | `git --version` | Ubuntu package manager; on Unraid use a persistent package/container route, never `/boot` |
| SSH client and keys | Ubuntu | Remote work on Unraid | `ssh -V`; test `ssh -o BatchMode=yes unraid true` | OpenSSH on Ubuntu; public key added to Unraid; config in [setup.md](setup.md) |
| Network and file basics | Ubuntu and usually Unraid | Downloads, sync, archives | `command -v curl wget rsync tar unzip` | Already partly present; package manager if missing |
| JSON / shell text helpers | Ubuntu; subset on Unraid | Inspect logs, APIs, configs | `command -v jq rg fd fdfind` | Ubuntu: package manager (`jq`, `ripgrep`, `fd-find`); note `fdfind` is the binary name on Ubuntu for `fd` |
| Python tooling | Ubuntu; not assumed on Unraid host | Scripts, tests, lint | `python3 --version`, `uv --version`, `ruff --version` | Ubuntu: system/versioned Python, `uv` for isolated tools; run Python jobs on Unraid in containers |
| Node.js / package runner | Ubuntu; not assumed on Unraid host | JS/TS projects, some plugins | `node --version`, `npm --version` | Node LTS through a version manager or official packages; keep project dependencies local |
| Containers | Unraid host (Docker); Ubuntu optional | Isolated tools, media/PDF/ML, long jobs | `docker --version`, then `docker info` if relevant | Use Unraid's Docker; on Ubuntu use Docker Engine from the official repo. Containers need persistent volume mounts for data and models |
| Developer helpers | Ubuntu optional | Linting, GitHub, long sessions | `shellcheck --version`, `gh --version`, `tmux -V` | Ubuntu package manager or official binary; `gh auth login` is interactive and handled by the user |
| Media / PDF / OCR / archives | Containers by default on Unraid; optional on Ubuntu | ffmpeg, tesseract, pdftotext, 7z | `command -v ffmpeg tesseract pdftotext 7z` | Prefer an on-demand container with the working directory mounted; on Ubuntu use the package manager if needed often |
| Local model runtime (e.g. Ollama) | Unraid optional, or a GPU machine | Private/advisory local models | `command -v ollama && ollama list` | Not required for baseline. Docker on Unraid with a persistent model volume; check RAM/VRAM/disk, sharing and ports first. See [model-policy.md](model-policy.md) |
| MCP servers and extra tools | Per client, optional | Extra integrations (docs, browser, CAD, etc.) | `opencode mcp list` | Add only when a task needs one, using current OpenCode docs/commands; keep tokens in environment/auth stores, never in this repo |
| Browser / desktop automation | Ubuntu optional | Checking web UIs or desktop apps | Client-specific | Add only when needed; browser checks are required for UI work anyway |

### Machine labels

| Label | What it is | How it is reached | Persistent workspace |
|---|---|---|---|
| `ubuntu-laptop` | Ubuntu workstation running OpenCode | local shell | `~/opencode-harness` (planned) |
| `unraid` | Unraid server host and its containers | `ssh unraid` (planned alias) | `/mnt/user/appdata/opencode-harness` (planned) |

The labels and paths are proposals. Confirm and record the real alias/path in [setup.md](setup.md); do not write real IP addresses or hostnames into this repo.

## Running the audit

From the repo on Ubuntu:

```bash
bash scripts/audit-environment.sh ubuntu-laptop
ssh -o BatchMode=yes unraid 'bash -s -- unraid' < scripts/audit-environment.sh
```

The script is read-only. It checks which commands exist and asks a few for their version; it never installs, uses `sudo`, downloads, contacts external hosts, reads credential files, or changes configuration.

The audit does **not** check model availability. That is separate:

```bash
opencode models
```

Model availability, pricing and quotas change. Choose and record models in [setup.md](setup.md), not here.

## Verified inventory

Use only these statuses: `available`, `missing`, `optional-skipped`, `not-checked`, `retired`.

Nothing has been verified on your machines yet. Replace the placeholder row when the first real result is recorded.

| Machine | Tool | Status | Version | Last verified | Notes |
|---|---|---|---|---|---|
| _not audited_ | - | not-checked | - | - | Run the bootstrap setup |
| | | | | | |

### How to add or update a row

- Machine: `ubuntu-laptop` or `unraid` (not a real hostname or username).
- Tool: command name, or `container:<image>` for something only available in a container.
- Status: one of the five values above. If an install succeeded but a fresh shell cannot see it yet, record `not-checked` and note "PATH not verified".
- Version: first line of the version output, trimmed; `-` if there is no version (for example, a shell built-in or alias).
- Date: `YYYY-MM-DD` when the check ran.
- Notes: one short phrase, for example `core`, `installed after approval`, `container-only`, `optional-skipped by user`, `removed YYYY-MM-DD`.

A container-only temporary tool (`docker run --rm ...`) is not a host install. Record it as `container:<image>` if it will be reused, or just mention it in the journal if it was a one-off.

## Local models and weights

- Model weights are large files, not repo content. Keep them out of git; on Unraid store them under persistent array storage (for example a Docker volume under `/mnt/user/appdata/...`).
- Never download a model during the read-only audit. Check free disk, RAM/VRAM, hardware sharing and network exposure first, then ask for explicit approval with size/time estimates.
- If a model server is exposed on the network, bind it to localhost/LAN/tailnet only and never publish it directly to the internet. Check current docs and authentication options before exposing anything.
- Record the chosen runtime and model name/quantization in [setup.md](setup.md) after it actually works. Do not pin prices or model IDs in this map.
