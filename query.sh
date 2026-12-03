#!/usr/bin/env bash
# hhdm-help query — local grep without AI
set -euo pipefail

SKILL_ROOT=""
HERE="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
if [ -f "$HERE/SKILL.md" ]; then SKILL_ROOT="$HERE"
elif [ -f "$HERE/hhdm-help/SKILL.md" ]; then SKILL_ROOT="$HERE/hhdm-help"
else SKILL_ROOT="$HERE"; fi

PATH_ARG="docs"
LIST=0
REGEX=0
QUERY=()

while [ $# -gt 0 ]; do
  case "$1" in
    --path) PATH_ARG="$2"; shift 2 ;;
    --list) LIST=1; shift ;;
    --regex) REGEX=1; shift ;;
    -h|--help)
      echo "Usage: ./query.sh [--path docs] [--list] [--regex] <keyword>..."
      echo "Example: ./query.sh tyre mileage"
      exit 0 ;;
    *) QUERY+=("$1"); shift ;;
  esac
done

if [ ${#QUERY[@]} -eq 0 ]; then
  echo "Usage: ./query.sh [--path docs] [--list] [--regex] <keyword>..." >&2
  exit 1
fi

ROOT="$SKILL_ROOT/$PATH_ARG"
[ -d "$ROOT" ] || { echo "Path not found: $ROOT" >&2; exit 1; }

# Build grep -E pattern: all keywords must match (AND) on same file via multiple greps
TMPHITS="$(mktemp)"
trap 'rm -f "$TMPHITS"' EXIT

# Start with all files, intersect
FIRST=1
CAND="$TMPHITS.all"
: > "$CAND"
find "$ROOT" -type f \( -name '*.md' -o -name '*.csv' -o -name '*.txt' -o -name '*.json' \) > "$CAND"

for q in "${QUERY[@]}"; do
  NEXT="$CAND.next"
  : > "$NEXT"
  while IFS= read -r f; do
    [ -f "$f" ] || continue
    if [ "$REGEX" -eq 1 ]; then
      grep -Eq "$q" "$f" && echo "$f" >> "$NEXT"
    else
      grep -Fiq -- "$q" "$f" && echo "$f" >> "$NEXT"
    fi
  done < "$CAND"
  mv "$NEXT" "$CAND"
done

COUNT=$(wc -l < "$CAND" | tr -d ' ')
if [ "$LIST" -eq 1 ] || [ "$COUNT" -gt 40 ]; then
  while IFS= read -r f; do
    echo "${f#"$SKILL_ROOT"/}"
  done < "$CAND"
  echo "---"
  echo "files_with_hits=$COUNT"
  [ "$COUNT" -gt 0 ]
  exit $?
fi

while IFS= read -r f; do
  rel="${f#"$SKILL_ROOT"/}"
  if [ "$REGEX" -eq 1 ]; then
    grep -En "$q" "$f" 2>/dev/null | head -n 40 | while IFS= read -r line; do
      echo "$rel:$line"
    done
  else
    # multi-keyword: print lines containing first keyword as approximation when listing
    grep -Fin -- "${QUERY[0]}" "$f" 2>/dev/null | head -n 40 | while IFS= read -r line; do
      echo "$rel:$line"
    done
  fi
done < "$CAND"

echo "---"
echo "files_with_hits=$COUNT"
[ "$COUNT" -gt 0 ]
