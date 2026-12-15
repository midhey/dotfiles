#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

for config in common/shell/.zshrc macos/shell/zshrc.zsh linux/shell/zshrc.zsh windows/wsl/zshrc.zsh profiles/work/shell/.zshrc profiles/work/shell/p10k.zsh; do
  zsh -fn "$config"
done
bash -n scripts/install.sh scripts/check.sh scripts/check-secrets.sh macos/defaults.sh
jq empty macos/terminal/iterm2-profile.json profiles/work/iterm2-profile.json windows/terminal/settings.json

if command -v python3 >/dev/null 2>&1; then
  while IFS= read -r file; do
    python3 -c 'import pathlib, sys, tomllib; tomllib.loads(pathlib.Path(sys.argv[1]).read_text())' "$file"
  done < <(find . -type f -name '*.toml' -not -path './.git/*')
fi

if command -v pwsh >/dev/null 2>&1; then
  pwsh -NoProfile -Command '$errors = $null; [System.Management.Automation.Language.Parser]::ParseFile("scripts/install.ps1", [ref]$null, [ref]$errors) > $null; if ($errors.Count) { $errors | ForEach-Object { Write-Error $_ }; exit 1 }'
else
  echo "PowerShell is unavailable; skipped native PowerShell parser validation."
fi

git diff --check
scripts/check-secrets.sh
scripts/install.sh --dry-run
if [[ "$(uname -s)" == "Darwin" ]]; then
  scripts/install.sh --profile work --brew --dry-run
fi
