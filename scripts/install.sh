#!/usr/bin/env bash
set -euo pipefail

DRY_RUN=false
BACKUP_EXISTING=false
APPLY_BREW=false
APPLY_MACOS_DEFAULTS=false

usage() {
  cat <<'EOF'
Usage: scripts/install.sh [options]
  --dry-run             Print actions without changing files.
  --backup-existing     Back up conflicting destinations before linking.
  --brew                Run the curated macOS Brewfile (macOS only).
  --macos-defaults      Apply the safe macOS defaults (macOS only).
  -h, --help            Show this help.
EOF
}

while (($#)); do
  case "$1" in
    --dry-run) DRY_RUN=true ;;
    --backup-existing) BACKUP_EXISTING=true ;;
    --brew) APPLY_BREW=true ;;
    --macos-defaults) APPLY_MACOS_DEFAULTS=true ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_SUFFIX="backup.$(date +%Y%m%d-%H%M%S)"
CONFLICTS=0

case "$(uname -s)" in
  Darwin) PLATFORM="macos" ;;
  Linux)
    if [[ -r /proc/version ]] && grep -qi microsoft /proc/version; then
      PLATFORM="wsl"
    else
      PLATFORM="linux"
    fi
    ;;
  *) echo "Unsupported platform. Use scripts/install.ps1 on Windows." >&2; exit 1 ;;
esac

say_action() {
  if $DRY_RUN; then printf '[dry-run] %s\n' "$*"; else printf '%s\n' "$*"; fi
}

ensure_directory() {
  local directory="$1"
  [[ -d "$directory" ]] && return 0
  say_action "create directory: $directory"
  $DRY_RUN || mkdir -p "$directory"
}

link_file() {
  local source="$1" destination="$2" parent backup
  parent="$(dirname "$destination")"
  ensure_directory "$parent"

  if [[ -L "$destination" && "$(readlink "$destination")" == "$source" ]]; then
    say_action "already linked: $destination"
    return 0
  fi

  if [[ -e "$destination" || -L "$destination" ]]; then
    if ! $BACKUP_EXISTING; then
      say_action "conflict, left unchanged: $destination"
      CONFLICTS=$((CONFLICTS + 1))
      return 0
    fi
    backup="${destination}.${BACKUP_SUFFIX}"
    say_action "back up: $destination -> $backup"
    $DRY_RUN || mv "$destination" "$backup"
  fi

  say_action "link: $destination -> $source"
  $DRY_RUN || ln -s "$source" "$destination"
}

link_file "$ROOT/common/shell/.zshrc" "$HOME/.zshrc"
link_file "$ROOT/common/git/.gitconfig" "$HOME/.gitconfig"
link_file "$ROOT/common/tmux/.tmux.conf" "$HOME/.tmux.conf"

case "$PLATFORM" in
  macos)
    link_file "$ROOT/macos/tmux/platform.conf" "$HOME/.tmux.platform.conf"
    link_file "$ROOT/macos/terminal/iterm2-profile.json" "$HOME/Library/Application Support/iTerm2/DynamicProfiles/dotfiles.json"
    ;;
  linux) link_file "$ROOT/linux/tmux/platform.conf" "$HOME/.tmux.platform.conf" ;;
  wsl) link_file "$ROOT/windows/wsl/tmux.conf" "$HOME/.tmux.platform.conf" ;;
esac

if $APPLY_BREW; then
  [[ "$PLATFORM" == "macos" ]] || { echo "--brew is only supported on macOS." >&2; exit 1; }
  command -v brew >/dev/null 2>&1 || { echo "Homebrew is not installed." >&2; exit 1; }
  say_action "run: brew bundle --file $ROOT/macos/Brewfile"
  $DRY_RUN || brew bundle --file "$ROOT/macos/Brewfile"
fi

if $APPLY_MACOS_DEFAULTS; then
  [[ "$PLATFORM" == "macos" ]] || { echo "--macos-defaults is only supported on macOS." >&2; exit 1; }
  say_action "apply safe macOS defaults"
  $DRY_RUN || "$ROOT/macos/defaults.sh" --apply
fi

if ((CONFLICTS > 0)); then
  echo "$CONFLICTS destination(s) were left unchanged. Re-run with --backup-existing after reviewing the dry run." >&2
  $DRY_RUN || exit 1
fi

echo "Done for platform: $PLATFORM"
