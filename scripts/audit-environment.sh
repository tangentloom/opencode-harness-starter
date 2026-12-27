#!/usr/bin/env bash
# Read-only environment audit for the OpenCode harness.
#
# Usage:
#   bash scripts/audit-environment.sh [label]
#   ssh -o BatchMode=yes unraid 'bash -s -- unraid' < scripts/audit-environment.sh
#
# It only checks command availability and prints versions. It never installs,
# uses sudo, downloads, reads credential files, or changes configuration.

set -u

label="${1:-local}"

have() {
  command -v "$1" >/dev/null 2>&1
}

clean_line() {
  tr -d '\r' | sed -n '1p' | cut -c 1-120
}

capture_short() {
  local out=""
  if have timeout; then
    out="$(timeout 3 "$@" 2>&1 || true)"
  else
    out="$("$@" 2>&1 || true)"
  fi
  printf '%s\n' "$out" | clean_line
}

version_of() {
  local bin="$1"
  case "$bin" in
    ssh | ssh-keygen)
      if have ssh; then
        capture_short ssh -V
      fi
      ;;
    tmux)
      capture_short tmux -V
      ;;
    ffmpeg)
      capture_short ffmpeg -version
      ;;
    pdftotext)
      capture_short pdftotext -v
      ;;
    7z)
      capture_short 7z
      ;;
    *)
      capture_short "$bin" --version
      ;;
  esac
}

tool_row() {
  local category="$1" name="$2" bin="$3" ver="-"
  if have "$bin"; then
    ver="$(version_of "$bin")"
    [ -n "$ver" ] || ver="-"
    printf '| %s | %s | available | %s |\n' "$category" "$name" "$ver"
  else
    printf '| %s | %s | missing | - |\n' "$category" "$name"
  fi
}

fd_row() {
  if have fd; then
    tool_row "Search" "fd" "fd"
  elif have fdfind; then
    tool_row "Search" "fd (binary: fdfind)" "fdfind"
  else
    printf '| %s | %s | missing | - |\n' "Search" "fd"
  fi
}

os_name="$(uname -srm 2>/dev/null || printf 'unknown')"
generated="$(date -u +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || printf 'unknown')"

root_fs="unknown"
if have findmnt; then
  root_fs="$(findmnt -n -o FSTYPE / 2>/dev/null | clean_line || true)"
  [ -n "$root_fs" ] || root_fs="unknown"
fi

boot_info="not found"
if have findmnt; then
  boot_info="$(findmnt -n -o FSTYPE,OPTIONS /boot 2>/dev/null | clean_line || true)"
  [ -n "$boot_info" ] || boot_info="not found"
fi

opencode_cfg="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
if [ -d "$opencode_cfg" ]; then
  cfg_state="present (not inspected)"
else
  cfg_state="not present"
fi

printf '# Environment audit: %s\n\n' "$label"
printf -- '- Generated (UTC): %s\n' "$generated"
printf -- '- OS / kernel / arch: %s\n' "$os_name"
printf -- '- Shell: %s\n' "${SHELL:-unknown}"
printf -- '- Root filesystem type: %s\n' "$root_fs"
printf -- '- /boot filesystem and mount options: %s\n' "$boot_info"
printf -- '- OpenCode config directory: %s\n' "$cfg_state"
printf -- '- Audit mode: read-only (no installs, no sudo, no network calls)\n\n'

printf '## Tools\n\n'
printf '| Category | Tool | Status | Version |\n'
printf '|---|---|---|---|\n'
tool_row "Core" "bash" "bash"
tool_row "Core" "git" "git"
tool_row "Core" "curl" "curl"
tool_row "Core" "wget" "wget"
tool_row "Core" "ssh" "ssh"
tool_row "Core" "ssh-keygen" "ssh-keygen"
tool_row "Core" "rsync" "rsync"
tool_row "Agent" "opencode" "opencode"
tool_row "Search" "rg (ripgrep)" "rg"
fd_row
tool_row "Data" "jq" "jq"
tool_row "Language" "python3" "python3"
tool_row "Language" "uv" "uv"
tool_row "Language" "node" "node"
tool_row "Language" "npm" "npm"
tool_row "Language" "bun" "bun"
tool_row "Lint" "ruff" "ruff"
tool_row "Lint" "shellcheck" "shellcheck"
tool_row "Ops" "docker" "docker"
tool_row "Ops" "gh" "gh"
tool_row "Ops" "tmux" "tmux"
tool_row "Media" "ffmpeg" "ffmpeg"
tool_row "Media" "tesseract" "tesseract"
tool_row "Media" "pdftotext" "pdftotext"
tool_row "Media" "7z" "7z"
tool_row "Local AI" "ollama" "ollama"

printf '\n## Notes\n\n'
# Markdown code spans below use literal backticks, not command substitution.
# shellcheck disable=SC2016
printf -- '- `available` means the command is on PATH in this shell; it does not prove a service is running or configured.\n'
# shellcheck disable=SC2016
printf -- '- `version` is the first line of the version output, trimmed to 120 characters; `-` means no version was reported.\n'
# shellcheck disable=SC2016
printf -- '- Model availability is not checked here. Run `opencode models` after signing in.\n'
printf -- '- Do not commit this raw output. Record sanitized rows in docs/toolbox.md.\n'
