#!/usr/bin/env bash
set -euo pipefail

DRY_RUN=false
BACKUP_EXISTING=false
APPLY_BREW=false
APPLY_MACOS_DEFAULTS=false
PROFILE=common

usage() {
  cat <<'EOF'
Usage: scripts/install.sh [options]
  --dry-run             Print actions without changing files.
  --backup-existing     Back up conflicting destinations before linking.
  --profile NAME        Select common (default) or work (macOS only).
  --brew                Apply the macOS and selected profile Brewfiles.
  --macos-defaults      Apply the safe macOS defaults (macOS only).
  -h, --help            Show this help.
EOF
}

while (($#)); do
  case "$1" in
    --dry-run) DRY_RUN=true ;;
    --backup-existing) BACKUP_EXISTING=true ;;
    --profile)
      if (($# < 2)); then
        echo "--profile requires common or work." >&2
        exit 2
      fi
      PROFILE=$2
      shift
      ;;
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

case "$PROFILE" in
  common) ;;
  work)
    [[ "$PLATFORM" == "macos" ]] || { echo "The work profile is only supported on macOS." >&2; exit 1; }
    ;;
  *) echo "Unknown profile: $PROFILE" >&2; usage >&2; exit 2 ;;
esac

if $APPLY_BREW; then
  [[ "$PLATFORM" == "macos" ]] || { echo "--brew is only supported on macOS." >&2; exit 1; }
  if ! $DRY_RUN && ! command -v brew >/dev/null 2>&1; then
    echo "Homebrew is not installed." >&2
    exit 1
  fi
fi

if $APPLY_MACOS_DEFAULTS && [[ "$PLATFORM" != "macos" ]]; then
  echo "--macos-defaults is only supported on macOS." >&2
  exit 1
fi

say_action() {
  if $DRY_RUN; then printf '[dry-run] %s\n' "$*"; else printf '%s\n' "$*"; fi
}

apply_brewfile() {
  local brewfile="$1"
  say_action "run: brew bundle --file $brewfile"
  $DRY_RUN || brew bundle --file "$brewfile"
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
    backup="${3:-$parent}/${destination##*/}.${BACKUP_SUFFIX}"
    say_action "back up: $destination -> $backup"
    $DRY_RUN || mv "$destination" "$backup"
  fi

  say_action "link: $destination -> $source"
  $DRY_RUN || ln -s "$source" "$destination"
}

if [[ "$PROFILE" == "work" ]]; then
  link_file "$ROOT/profiles/work/shell/.zshrc" "$HOME/.zshrc"
else
  link_file "$ROOT/common/shell/.zshrc" "$HOME/.zshrc"
fi
link_file "$ROOT/common/git/.gitconfig" "$HOME/.gitconfig"
link_file "$ROOT/common/tmux/.tmux.conf" "$HOME/.tmux.conf"

case "$PLATFORM" in
  macos)
    link_file "$ROOT/macos/tmux/platform.conf" "$HOME/.tmux.platform.conf"
    iterm_support="$HOME/Library/Application Support/iTerm2"
    if [[ "$PROFILE" == "work" ]]; then
      link_file "$ROOT/profiles/work/iterm2-profile.json" "$iterm_support/DynamicProfiles/dotfiles-work.json" "$iterm_support"
    else
      link_file "$ROOT/macos/terminal/iterm2-profile.json" "$iterm_support/DynamicProfiles/dotfiles.json" "$iterm_support"
    fi
    ;;
  linux) link_file "$ROOT/linux/tmux/platform.conf" "$HOME/.tmux.platform.conf" ;;
  wsl) link_file "$ROOT/windows/wsl/tmux.conf" "$HOME/.tmux.platform.conf" ;;
esac

if $APPLY_BREW; then
  apply_brewfile "$ROOT/macos/Brewfile"
  if [[ "$PROFILE" == "work" ]]; then
    apply_brewfile "$ROOT/profiles/work/Brewfile"
  fi
fi

if $APPLY_MACOS_DEFAULTS; then
  say_action "apply safe macOS defaults"
  $DRY_RUN || "$ROOT/macos/defaults.sh" --apply
fi

if ((CONFLICTS > 0)); then
  echo "$CONFLICTS destination(s) were left unchanged. Re-run with --backup-existing after reviewing the dry run." >&2
  $DRY_RUN || exit 1
fi

echo "Done for platform: $PLATFORM (profile: $PROFILE)"
