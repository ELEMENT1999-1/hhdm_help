#!/usr/bin/env bash
# Validate hhdm-help package before publish / on CI
set -euo pipefail

ROOT="${1:-.}"
FAIL=0

fail() { echo "FAIL: $*" >&2; FAIL=1; }
ok() { echo "OK:   $*"; }

# locate skill root (repo root or hhdm-help/)
if [ -f "$ROOT/SKILL.md" ]; then
  SKILL="$ROOT"
elif [ -f "$ROOT/hhdm-help/SKILL.md" ]; then
  SKILL="$ROOT/hhdm-help"
else
  echo "FAIL: SKILL.md not found under $ROOT" >&2
  exit 1
fi

echo "Skill root: $SKILL"

# 1) frontmatter name
if head -n 5 "$SKILL/SKILL.md" | grep -q '^name: hhdm-help'; then
  ok "SKILL.md name: hhdm-help"
else
  fail "SKILL.md frontmatter missing name: hhdm-help"
fi

# 2) help pages count (expect 131 markdown under docs/pages)
PAGE_COUNT=$(find "$SKILL/docs/pages" -type f -name '*.md' 2>/dev/null | wc -l | tr -d ' ')
if [ "$PAGE_COUNT" -ge 131 ]; then
  ok "docs/pages markdown count=$PAGE_COUNT (>=131)"
else
  fail "docs/pages count=$PAGE_COUNT (expected >=131)"
fi

# 3) required files
for f in \
  docs/INDEX.md \
  docs/OPERATIONS.md \
  docs/api-endpoints.md \
  docs/api-writable-parameters.md \
  docs/reverse/REVERSE-NOTES.md \
  docs/reverse/entity-fields-full.csv \
  install.ps1 \
  install.sh \
  version.json \
  locales/zh-CN.json
do
  if [ -f "$SKILL/$f" ]; then ok "exists $f"; else fail "missing $f"; fi
done

# 4) no credential-like secrets
if grep -RIl --exclude-dir=.git -E 'ApiKey[[:space:]]*[:=][[:space:]]*[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-' "$SKILL" >/dev/null 2>&1; then
  fail "credential-like ApiKey=UUID pattern found"
else
  ok "no ApiKey=UUID pattern"
fi

# 5) no known personal email in docs (pattern split so script self-match is impossible)
EMAIL_PAT='er''ic@climax-racing'
if grep -RIl --exclude-dir=.git -- "$EMAIL_PAT" "$SKILL/docs" >/dev/null 2>&1; then
  fail "personal email found in docs"
else
  ok "no personal email in docs"
fi

# 6) plugin skeleton present
if [ -f "$SKILL/templates/plugin-skeleton/PluginInfo.json" ]; then
  ok "plugin skeleton present"
else
  fail "plugin skeleton missing"
fi

# 7) install.ps1 has cloneCode fix
if grep -q 'cloneCode' "$SKILL/install.ps1" 2>/dev/null; then
  ok "install.ps1 has cloneCode fix"
else
  fail "install.ps1 missing cloneCode fix"
fi

if [ "$FAIL" -ne 0 ]; then
  echo "VALIDATION FAILED" >&2
  exit 1
fi
echo "VALIDATION PASSED"
