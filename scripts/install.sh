#!/usr/bin/env bash
# Symlink each skills/<name>/ into ~/.claude/skills/<name>.
# Usage: scripts/install.sh [--uninstall]
# Never overwrites a real directory or a symlink that points elsewhere.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
target="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
mkdir -p "$target"

for dir in "$repo"/skills/*/; do
  name="$(basename "$dir")"
  [[ "$name" == _* ]] && continue          # skip _template etc.
  src="${dir%/}"
  dest="$target/$name"

  if [[ "${1:-}" == "--uninstall" ]]; then
    if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
      rm "$dest" && echo "removed  $name"
    fi
    continue
  fi

  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    echo "ok       $name"
  elif [[ -e "$dest" || -L "$dest" ]]; then
    echo "SKIP     $name (already exists at $dest, not ours)" >&2
  else
    ln -s "$src" "$dest" && echo "linked   $name"
  fi
done
