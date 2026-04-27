#!/usr/bin/env bash
# trip-canvas doctor: classify each capability as ready / degraded / missing
# and print exact remediation. Exit code = number of missing/degraded capabilities.

set -u

# Colors
if [[ -t 1 ]]; then
  G=$'\033[32m'; Y=$'\033[33m'; R=$'\033[31m'; B=$'\033[1m'; N=$'\033[0m'
else
  G=""; Y=""; R=""; B=""; N=""
fi

pass=0
warn=0
fail=0

print_status() {
  local name="$1" status="$2" detail="$3"
  case "$status" in
    ready)    echo "${G}✅ ready${N}    ${B}$name${N}  $detail"; ((pass++)) ;;
    degraded) echo "${Y}⚠ degraded${N} ${B}$name${N}  $detail"; ((warn++)) ;;
    missing)  echo "${R}❌ missing${N}  ${B}$name${N}  $detail"; ((fail++)) ;;
  esac
}

print_setup() {
  local title="$1"; shift
  echo ""
  echo "  ${B}Setup — $title:${N}"
  for line in "$@"; do
    echo "    $line"
  done
}

echo "${B}trip-canvas doctor${N}"
echo "==================="
echo ""

# --- xiaohongshu-deep-research ---------------------------------------------
xhs_status="missing"
xhs_detail=""
if command -v opencli >/dev/null 2>&1; then
  if opencli xiaohongshu --help >/dev/null 2>&1; then
    # Check Chrome Bridge Extension status via doctor
    doc_out="$(opencli doctor 2>&1 || true)"
    if echo "$doc_out" | grep -qiE "extension.*connected|✅.*xiaohongshu|extension.*ok"; then
      xhs_status="ready"
      xhs_detail="opencli + Chrome Bridge connected"
    elif echo "$doc_out" | grep -qiE "extension.*not connected|extension.*missing"; then
      xhs_status="degraded"
      xhs_detail="opencli installed but Chrome Bridge Extension not connected (search may still work via cache)"
    else
      # opencli xiaohongshu --help works → at least the subcommand is registered
      xhs_status="degraded"
      xhs_detail="opencli xiaohongshu subcommand present, doctor signal unclear"
    fi
  else
    xhs_detail="opencli installed but xiaohongshu subcommand not registered"
  fi
else
  xhs_detail="opencli not installed"
fi

print_status "xiaohongshu-deep-research" "$xhs_status" "$xhs_detail"
if [[ "$xhs_status" != "ready" ]]; then
  print_setup "xiaohongshu-deep-research (ranked: 重中之重)" \
    "1. brew install opencli  (or follow https://github.com/opencli/opencli installation)" \
    "2. Install Chrome Bridge Extension v1.0.2+ from opencli releases" \
    "3. In Chrome: chrome://extensions/ → Reload the extension after install" \
    "4. Verify: opencli doctor   (look for 'extension connected')" \
    "5. Test: opencli xiaohongshu search '测试' --limit 3" \
    "" \
    "Missing impact: Stage 3 falls back to firecrawl/web_search → loses ~50% first-hand info & ~all original photos."
fi

# --- public-deploy-cloudflare -----------------------------------------------
cf_status="missing"
cf_detail=""
if command -v wrangler >/dev/null 2>&1; then
  wrangler_version="$(wrangler --version 2>/dev/null | head -1 || echo unknown)"
  # Check login state — wrangler whoami exits 0 only when logged in
  if wrangler whoami >/dev/null 2>&1; then
    cf_status="ready"
    cf_detail="wrangler $wrangler_version, logged in"
  else
    cf_status="degraded"
    cf_detail="wrangler $wrangler_version installed but not logged in"
  fi
else
  cf_detail="wrangler not installed"
fi

print_status "public-deploy-cloudflare" "$cf_status" "$cf_detail"
if [[ "$cf_status" != "ready" ]]; then
  print_setup "public-deploy-cloudflare (optional)" \
    "1. npm install -g wrangler" \
    "2. wrangler login" \
    "3. Verify: wrangler whoami" \
    "" \
    "Missing impact: Stage 5 outputs only local plan.html; no public URL." \
    "Alternatives: vercel / netlify / github-pages — see references/stage5-deploy.md."
fi

# --- always-on baseline ----------------------------------------------------
echo ""
echo "${B}Baseline (always required, should never fail):${N}"

# firecrawl tool availability is at OpenClaw runtime layer — we can't probe it
# from a subprocess; treat as ready and let runtime surface errors if missing.
print_status "firecrawl" "ready" "(provided by OpenClaw runtime — verified at tool-call time)"
print_status "web_search" "ready" "(provided by OpenClaw runtime)"

echo ""
echo "==================="
echo "Summary: ${G}$pass ready${N} · ${Y}$warn degraded${N} · ${R}$fail missing${N}"

# Exit code = number of issues (0 = perfect)
exit $((warn + fail))
