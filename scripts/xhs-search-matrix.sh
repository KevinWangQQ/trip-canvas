#!/usr/bin/env bash
# xhs-search-matrix.sh: run the 4-pattern keyword matrix per destination
# Usage: bash xhs-search-matrix.sh <destination> [<month>] [<limit-per-pattern>]
# Output: NDJSON (one note metadata per line) on stdout, summary on stderr.

set -u

if [[ $# -lt 1 ]]; then
  cat <<EOF >&2
usage: $0 <destination> [month-cn] [limit-per-pattern]
  destination       e.g. "Moab" or "丹佛"
  month-cn          optional, e.g. "5月" — when set, adds <地名> <月份> pattern
  limit-per-pattern default 30

Patterns run:
  1. <地名> 攻略
  2. <地名> N天 (uses 4天 by default; pass days as 4th arg if needed)
  3. <地名> 踩坑
  4. <地名> <月份>   (only if month provided)

Example:
  bash xhs-search-matrix.sh "Moab" "5月" 30 > moab-corpus.ndjson
EOF
  exit 2
fi

dest="$1"
month="${2:-}"
limit="${3:-30}"
days="${4:-4}"

if ! command -v opencli >/dev/null 2>&1; then
  echo "❌ opencli not installed — cannot run xhs research" >&2
  exit 1
fi

# Build keyword list
keywords=(
  "$dest 攻略"
  "$dest ${days}天"
  "$dest 踩坑"
)
[[ -n "$month" ]] && keywords+=("$dest $month")

total=0
echo "▶ Running matrix for '$dest' (limit $limit per pattern)" >&2

for kw in "${keywords[@]}"; do
  echo "  → search: $kw" >&2
  if ! opencli xiaohongshu search "$kw" --limit "$limit" --json 2>/dev/null; then
    echo "    ⚠ search failed for '$kw' (continuing)" >&2
    continue
  fi
done | jq -c '.' 2>/dev/null | sort -u | tee >(wc -l | xargs -I{} echo "  total unique notes: {}" >&2)

echo "" >&2
echo "Next: pipe stdout through filter (likes, recency) then opencli xiaohongshu note-full <id> for kept ids." >&2
