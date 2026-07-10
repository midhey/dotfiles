#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" != "--apply" ]]; then
  cat <<'EOF'
Dry run: the following safe preferences would be applied:
  - dark appearance and visible filename extensions
  - disabled automatic spelling correction and press-and-hold
  - Finder path and status bars
  - Dock tile size 65 and no recent applications

Run macos/defaults.sh --apply to make these changes.
EOF
  exit 0
fi

[[ "$(uname -s)" == "Darwin" ]] || {
  echo "macOS defaults can only be applied on macOS." >&2
  exit 1
}

defaults write NSGlobalDomain AppleInterfaceStyle -string "Dark"
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true

defaults write com.apple.dock tilesize -int 65
defaults write com.apple.dock show-recents -bool false

echo "Preferences applied. Restart Finder or Dock when convenient to see every change."
