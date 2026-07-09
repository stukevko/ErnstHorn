#!/usr/bin/env bash
# Lokal: Änderungen committen und auf GitHub pushen
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

MSG="${1:-Update Ernst Horn website}"

echo "▸ Status"
git status -sb

if git diff --quiet && git diff --cached --quiet; then
  echo "✓ Nichts zu committen — alles aktuell."
  git push origin main 2>/dev/null && echo "✓ Push OK" || true
  exit 0
fi

git add -A
git commit -m "$MSG"
git push origin main

echo ""
echo "✓ Gepusht → https://github.com/stukevko/ErnstHorn"
echo ""
echo "VM Update:"
echo "  ssh user@vm 'cd /var/www/ernsthorn.kevko.studio && ./scripts/deploy.sh'"
