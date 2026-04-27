#!/usr/bin/env bash
# deploy-cf.sh: idempotent Cloudflare Pages deploy for a trip-canvas project
# Usage: bash deploy-cf.sh <trip-slug>
# Assumes project at projects/<trip-slug> with dist/ ready.

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "usage: $0 <trip-slug>" >&2
  exit 2
fi

slug="$1"
proj="projects/$slug"
dist="$proj/dist"

[[ -d "$dist" ]] || { echo "❌ dist/ not found at $dist" >&2; exit 2; }

# Mandatory: verify-build first
echo "▶ Pre-deploy verification..."
bash "$(dirname "$0")/verify-build.sh" "$proj" || {
  echo "❌ verify-build.sh failed — refusing to deploy. Fix issues then retry." >&2
  exit 1
}

# Write robots.txt disallow (privacy: trip plans contain Kevin's schedule)
cat > "$dist/robots.txt" <<'EOF'
User-agent: *
Disallow: /
EOF
echo "✅ robots.txt disallow written"

# Cloudflare Pages requires project to exist before deploy.
# `wrangler pages project create` is idempotent: returns success if already exists.
echo "▶ Ensuring CF Pages project '$slug' exists..."
if wrangler pages project list 2>/dev/null | grep -qE "^\|? *${slug}\b"; then
  echo "✅ project already exists"
else
  echo "→ creating project..."
  wrangler pages project create "$slug" --production-branch main || {
    echo "❌ project create failed — check 'wrangler whoami' and CF account permissions" >&2
    exit 1
  }
  echo "✅ project created"
fi

# Deploy. --branch main pins the production alias.
echo "▶ Deploying $dist → $slug..."
deploy_out=$(wrangler pages deploy "$dist" --project-name "$slug" --branch main 2>&1)
echo "$deploy_out"

# Extract URLs
preview_url=$(echo "$deploy_out" | grep -oE "https://[a-z0-9]+\.${slug}\.pages\.dev" | head -1)
prod_url="https://${slug}.pages.dev"

echo ""
echo "==================================="
echo "✅ DEPLOY COMPLETE"
echo "  Production: $prod_url"
[[ -n "$preview_url" ]] && echo "  This deploy:  $preview_url"
echo "==================================="
