#!/usr/bin/env bash
set -Eeuo pipefail

usage() {
  cat <<'USAGE'
Usage:
  ./install.sh [--dry-run] [--force] [--home PATH]

Installs the Codex -> Claude Code delegation files:
  AGENTS.md                    -> ~/.codex/AGENTS.md
  claude-delegate.config.toml  -> ~/.codex/claude-delegate.config.toml
  codex-claude-exec            -> ~/.local/bin/codex-claude-exec
  SKILL.md                     -> ~/.agents/skills/codex-claude-delegate/SKILL.md

Options:
  --dry-run    Print actions without writing files.
  --force      Overwrite existing files without creating .bak backups.
  --home PATH  Install under PATH instead of $HOME.
  -h, --help   Show this help.
USAGE
}

DRY_RUN=0
FORCE=0
INSTALL_HOME="${HOME:-}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    --home)
      if [[ $# -lt 2 || -z "${2:-}" ]]; then
        echo "Error: --home requires a path." >&2
        exit 2
      fi
      INSTALL_HOME="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "$INSTALL_HOME" ]]; then
  echo "Error: HOME is not set. Pass --home PATH." >&2
  exit 2
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

if [[ ! -d "$INSTALL_HOME" ]]; then
  if [[ "$DRY_RUN" == "1" ]]; then
    echo "[dry-run] mkdir -p $INSTALL_HOME"
  else
    mkdir -p "$INSTALL_HOME"
  fi
fi

if [[ -d "$INSTALL_HOME" ]]; then
  INSTALL_HOME="$(cd -- "$INSTALL_HOME" && pwd -P)"
fi

require_source() {
  local src="$1"

  if [[ ! -f "$SCRIPT_DIR/$src" ]]; then
    echo "Error: required source file is missing: $SCRIPT_DIR/$src" >&2
    exit 1
  fi
}

run() {
  if [[ "$DRY_RUN" == "1" ]]; then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
    return 0
  fi

  "$@"
}

backup_existing() {
  local target="$1"

  if [[ "$FORCE" == "1" || ! -e "$target" ]]; then
    return 0
  fi

  local backup="$target.bak.$(date +%Y%m%d-%H%M%S)"
  echo "Backing up existing file: $target -> $backup"
  run cp -p "$target" "$backup"
}

install_file() {
  local src="$1"
  local target="$2"
  local mode="$3"
  local target_dir

  target_dir="$(dirname -- "$target")"

  require_source "$src"
  echo "Installing $src -> $target"
  run mkdir -p "$target_dir"
  backup_existing "$target"
  run cp "$SCRIPT_DIR/$src" "$target"
  run chmod "$mode" "$target"
}

install_file "AGENTS.md" "$INSTALL_HOME/.codex/AGENTS.md" "0644"
install_file "claude-delegate.config.toml" "$INSTALL_HOME/.codex/claude-delegate.config.toml" "0644"
install_file "codex-claude-exec" "$INSTALL_HOME/.local/bin/codex-claude-exec" "0755"
install_file "SKILL.md" "$INSTALL_HOME/.agents/skills/codex-claude-delegate/SKILL.md" "0644"

cat <<EOF

Installed Codex -> Claude Code delegation files.

Make sure ~/.local/bin is on PATH before using:
  codex-claude-exec --help

EOF
