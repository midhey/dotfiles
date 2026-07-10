#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if command -v gitleaks >/dev/null 2>&1; then
  gitleaks git --redact --no-banner
  exit 0
fi

status=0
if git ls-files | grep -Eiq '(^|/)(\.env($|\.)|id_[^/]+|credentials?($|\.)|tokens?($|\.)|cookies?($|\.)|.*history.*)'; then
  echo "Secret scan failed: a tracked filename looks sensitive." >&2
  status=1
fi

pattern='BEGIN (RSA |OPENSSH |EC |DSA )?PRIVATE KEY|AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9_]{20,}|xox[baprs]-[A-Za-z0-9-]+|Authorization:[[:space:]]*(Bearer|Basic)[[:space:]]+[A-Za-z0-9._~+/-]+'
matches="$(git grep -IlE "$pattern" -- . ':!scripts/check-secrets.sh' || true)"
if [[ -n "$matches" ]]; then
  echo "Secret scan failed; inspect these files without printing matching lines:" >&2
  printf '%s\n' "$matches" >&2
  status=1
fi

((status == 0)) && echo "Fallback secret scan passed (install gitleaks for deeper scanning)."
exit "$status"
