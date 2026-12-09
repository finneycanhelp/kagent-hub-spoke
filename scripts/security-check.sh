#!/usr/bin/env bash
set -euo pipefail

project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$project_dir"

section() {
  printf '\n== %s ==\n' "$1"
}

section "Git status, including ignored files"
git status --ignored --short

section "Staged diff"
git --no-pager diff --cached

section "Tracked files"
git ls-files

if ! command -v gitleaks >/dev/null 2>&1; then
  echo "Gitleaks is required. On macOS, install it with: brew install gitleaks" >&2
  exit 1
fi

section "Working tree secret scan"
gitleaks dir --redact .

if git rev-parse --verify HEAD >/dev/null 2>&1; then
  section "Git history secret scan"
  gitleaks git --redact .
else
  section "Git history secret scan"
  echo "No commits exist yet; there is no Git history to scan."
fi

