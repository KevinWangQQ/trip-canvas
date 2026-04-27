# trip-canvas

> An OpenClaw skill for turning a one-line trip request into a deploy-ready, evidence-backed travel plan.

`trip-canvas` is a 6-stage pipeline that takes a request like *"5 days, Texas, end of April, road-trip"* and returns a single-page HTML itinerary you can deploy and share. It bakes in lessons from two real trips (April 2026: SoCal + Texas) so the next run avoids the same traps.

## What it does

```
Stage 1  Intake          → ask only what you can't infer
Stage 2  Constraints     → time / budget / pace / party
Stage 3  XHS Research    → opencli xiaohongshu first, scored corpus
Stage 4  Options         → ONE recommendation + reasoning, not a menu
Stage 5  Deploy          → Cloudflare Pages with verify-then-announce
Stage 6  Booking SOP     → checklist after the user picks
```

## Why a skill?

Most "plan a trip" prompts collapse because:
- The model picks shiny landmarks but doesn't have first-hand notes from people who actually went
- Images get matched to the wrong sections
- The HTML deploys but the user never sees a verified URL
- The agent buries the user under 5 options instead of recommending one

This skill encodes the recovery for each of those, plus a `doctor.sh` capability gate so degraded runs warn loudly instead of silently downgrading.

## Capability dependencies

| Capability | Why | Fallback |
|------------|-----|----------|
| `opencli xiaohongshu` (Chrome Bridge ext v1.0.2+) | first-hand Chinese-traveler notes | warn loudly, drop to firecrawl |
| `image_tool` (vision) | match downloaded photos to sections by content | warn, deploy without image-section validation |
| `wrangler` (Cloudflare Pages CLI) | deploy + share URL | local file-only |
| `firecrawl` | English/Reddit cross-check | optional |

Run `scripts/doctor.sh` before Stage 3 to verify all four.

## Install

```bash
git clone https://github.com/KevinWangQQ/trip-canvas.git ~/.openclaw/workspace/skills/trip-canvas
```

OpenClaw will auto-discover the skill on next session start. Trigger it by asking something like *"帮我做一份 [N] 天 [地点] 的攻略"*.

## Layout

```
SKILL.md                  - Entry point, the 6-stage pipeline
references/
  stage1-intake.md        - Question gate by detail level
  stage2-constraints.md   - Constraints checklist
  stage3-xhs-research.md  - Search matrix + scoring
  stage4-options.md       - Single-recommendation rule
  stage5-deploy.md        - Cloudflare Pages playbook
  stage6-booking.md       - Post-pick SOP
  lessons.md              - The 5 baked-in failures and their guards
assets/templates/
  research.md             - Research note template
  plan.html               - Single-page HTML skeleton
scripts/
  doctor.sh               - Capability gate
  verify-build.sh         - HTML closure + image 200 + deploy URL
  xhs-search-matrix.sh    - Multi-query XHS sweep
  deploy-cf.sh            - Idempotent Cloudflare Pages deploy
```

## Lessons baked in

See `references/lessons.md` for the long-form, but in short:

1. **Always scan Kevin's wired-up tools before planning subagents** (xhs / mail agent / etc.)
2. **Subagent tail-truncation is real** — main session must independently `verify` after every dispatch
3. **Cloudflare Pages first-deploy needs `wrangler pages project create` first**
4. **Don't host trip images on public CDNs** — they break in 72h
5. **Every reply self-check: turns count, working-buffer, MEMORY.md size**

## License

MIT — use, fork, adapt for your own OpenClaw setup.
