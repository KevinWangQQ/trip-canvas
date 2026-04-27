#!/usr/bin/env bash
# verify-build.sh: four-check verification for a trip-canvas project
# Usage: bash verify-build.sh projects/<trip-slug>
# Exit 0 = pass, non-zero = fail (with reason printed).

set -u

if [[ $# -lt 1 ]]; then
  echo "usage: $0 projects/<trip-slug>" >&2
  exit 2
fi

proj="$1"
[[ -d "$proj" ]] || { echo "❌ project dir not found: $proj" >&2; exit 2; }

plan="$proj/plan.html"
research="$proj/research.md"
images_dir="$proj/images"
dist="$proj/dist"

fail=0

echo "▶ Verifying $proj"
echo ""

# Check 1: HTML structural integrity
echo "1) HTML closing tags"
if [[ ! -f "$plan" ]]; then
  echo "  ❌ plan.html not found"
  ((fail++))
elif ! grep -q "</body>" "$plan"; then
  echo "  ❌ </body> missing → subagent likely truncated tail"
  ((fail++))
elif ! grep -q "</html>" "$plan"; then
  echo "  ❌ </html> missing → subagent likely truncated tail"
  ((fail++))
else
  lines=$(wc -l < "$plan" | tr -d ' ')
  echo "  ✅ closed properly ($lines lines)"
fi

# Check 2: image references resolve locally
echo "2) Image references"
if [[ -f "$plan" ]]; then
  missing_imgs=()
  # Extract src="..." attributes that look like local paths (not http://, https://, data:)
  while IFS= read -r src; do
    [[ -z "$src" ]] && continue
    # Skip absolute URLs and data URIs
    [[ "$src" == http://* || "$src" == https://* || "$src" == data:* ]] && continue
    # Resolve relative to plan.html dir
    if [[ "$src" == /* ]]; then
      abs="$src"
    else
      abs="$proj/$src"
    fi
    [[ -f "$abs" ]] || missing_imgs+=("$src")
  done < <(grep -oE 'src="[^"]+"' "$plan" | sed -E 's/^src="([^"]+)"$/\1/')

  if [[ ${#missing_imgs[@]} -eq 0 ]]; then
    img_count=$(grep -c 'src=' "$plan" || true)
    echo "  ✅ all $img_count image refs resolve locally"
  else
    echo "  ❌ ${#missing_imgs[@]} broken image references:"
    for m in "${missing_imgs[@]}"; do echo "      - $m"; done
    ((fail++))
  fi
fi

# Check 3: research.md exists with sources
echo "3) research.md with citations"
if [[ ! -f "$research" ]]; then
  echo "  ⚠ research.md not present (warning, not blocker)"
elif ! grep -qE "\[src:" "$research"; then
  echo "  ❌ research.md has no [src:...] citations — research integrity violation"
  ((fail++))
else
  src_count=$(grep -cE "\[src:" "$research" || true)
  echo "  ✅ research.md has $src_count [src:...] citations"
fi

# Check 5: image-caption alignment (教训 #7 — TX trip 2026-04-26)
echo "5) Image-caption alignment"
if [[ -f "$plan" ]]; then
  # 5a: every <img> has non-empty alt
  bad_alt=$(python3 -c "
import re,sys
html=open('$plan').read()
imgs=re.findall(r'<img[^>]*>', html)
bad=[i for i in imgs if not re.search(r'alt=\"[^\"]+\"', i)]
for b in bad: print(b[:120])
print('---', len(bad), file=sys.stderr)
" 2>&1 1>/dev/null | tail -1 | awk '{print $2}')
  if [[ "${bad_alt:-0}" -gt 0 ]]; then
    echo "  ❌ $bad_alt <img> tags missing or empty alt attribute"
    ((fail++))
  else
    img_count=$(grep -cE '<img[^>]+alt=' "$plan" || true)
    echo "  ✅ all $img_count <img> tags have alt text"
  fi

  # 5b: every referenced image exists in _meta.json
  unmatched=0
  while IFS= read -r src; do
    [[ -z "$src" || "$src" == http* || "$src" == data:* ]] && continue
    # Expect path like images/<region>/<note_id>/<note_id>_N.jpg
    if [[ "$src" =~ images/([^/]+)/([^/]+)/([^/]+\.jpg)$ ]]; then
      region="${BASH_REMATCH[1]}"
      note="${BASH_REMATCH[2]}"
      filename="${BASH_REMATCH[3]}"
      meta="$proj/images/$region/$note/_meta.json"
      if [[ ! -f "$meta" ]]; then
        ((unmatched++))
      elif ! grep -q "\"filename\":\s*\"$filename\"\|\"filename\":\s*\"_${filename#${note}_}\"" "$meta" 2>/dev/null; then
        ((unmatched++))
      fi
    fi
  done < <(grep -oE 'src="[^"]+"' "$plan" | sed -E 's/^src="([^"]+)"$/\1/')
  if [[ $unmatched -gt 0 ]]; then
    echo "  ⚠ $unmatched image refs not registered in _meta.json (vision-tagging may be incomplete)"
  else
    echo "  ✅ all image refs registered in _meta.json"
  fi

  # 5c: highlights section exists
  if grep -qE 'id="highlights"|class="[^"]*highlights' "$plan"; then
    echo "  ✅ Highlights gallery section present"
  else
    echo "  ❌ Highlights gallery section missing (Stage 5 mandate)"
    ((fail++))
  fi
fi

# Check 4: dist/ in sync (for deploy)
echo "4) dist/ sync"
if [[ ! -d "$dist" ]]; then
  echo "  ⚠ dist/ missing — run before deploy: cp -r plan.html images dist/"
elif [[ ! -f "$dist/plan.html" && ! -f "$dist/index.html" ]]; then
  echo "  ❌ dist/ has no entry HTML (plan.html or index.html)"
  ((fail++))
elif [[ -f "$plan" ]]; then
  # plan.html newer than dist?
  plan_mtime=$(stat -f %m "$plan" 2>/dev/null || stat -c %Y "$plan")
  dist_html=""
  [[ -f "$dist/plan.html" ]] && dist_html="$dist/plan.html"
  [[ -z "$dist_html" && -f "$dist/index.html" ]] && dist_html="$dist/index.html"
  dist_mtime=$(stat -f %m "$dist_html" 2>/dev/null || stat -c %Y "$dist_html")
  if [[ "$plan_mtime" -gt "$dist_mtime" ]]; then
    echo "  ❌ plan.html newer than dist/ — sync needed before deploy"
    ((fail++))
  else
    echo "  ✅ dist/ in sync"
  fi
fi

echo ""
if [[ $fail -eq 0 ]]; then
  echo "✅ ALL CHECKS PASSED — safe to announce DONE-VERIFIED"
  exit 0
else
  echo "❌ $fail check(s) failed — main session must remediate before notifying user"
  exit 1
fi
