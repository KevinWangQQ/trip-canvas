---
name: trip-canvas
description: Plan a multi-day trip end-to-end with deep xiaohongshu (小红书) research as the first-class source. Use when the user says 「做一份 X 旅游攻略」「N 天去 Y 玩」「比较一下 A B 两地哪个值得去」「下周末出去玩想干嘛」「帮我规划 X 假期」 or describes a trip with dates+region+travelers. Produces a structured single-page HTML brief + research markdown with cited sources, real downloaded photos, and an optional public deploy. Requires `opencli xiaohongshu` (Chrome Bridge) for full power; degrades to firecrawl when missing. Optionally deploys to Cloudflare Pages; degrades to local HTML when not configured.
---

# trip-canvas

Turn a fuzzy travel ask into a decision-ready plan with real first-hand evidence. **小红书 is the heart of this skill — never bypass it when it's available.**

## ⚠️ READ FIRST: Capability check before any work

Before touching Stage 3+, run:

```bash
bash scripts/doctor.sh
```

Output classifies each capability as `ready` / `degraded` / `missing` and prints exact remediation commands. Only `xiaohongshu-deep-research` and `public-deploy-cloudflare` are conditional — base research/output works without them.

If `xiaohongshu-deep-research` is `missing` or `degraded`, **warn Kevin first**:

> ⚠️ 小红书通路不通（reason: <message from doctor>）。降级方案：firecrawl + web_search，会损失 50%+ 的一手实测信息。要 (A) 先修通路 (B) 接受降级 (C) 取消？

Wait for explicit answer. Do not silently fall back.

## Pipeline (6 stages, in order)

```
Stage 1: 需求评估 + 智能补全     (intake + smart-question)
Stage 2: 季节/管制硬约束          (seasonal & permit gates)
Stage 3: 信息搜集 — 小红书优先 ⭐ (xhs-first deep research)
Stage 4: 方案分支聚类             (cluster options from materials)
Stage 5: 输出 + 公网部署          (HTML + optional CF Pages)
Stage 6: 拍板 → 落地清单          (booking SOP after pick)
```

Each stage has a dedicated playbook in `references/`. Read the relevant one before executing that stage.

## Stage 1 · Intake + Smart Questions

Score the initial prompt's detail level. Ask only what blocks decisions.

| Detail | What's there | Action |
|--------|-------------|--------|
| **High** | days + origin + party + budget + theme + been-there-list | Skip to Stage 2 immediately |
| **Medium** | 1-2 critical fields missing | Ask only for those |
| **Low** | "做个旅游攻略" only | Send the **5-item key-decisions checklist** in one message |

**5-item checklist (the only questions allowed in Stage 1)**:

1. 天数 + 大致日期范围
2. 出发地 + 同行人数 + 谁开车 / 飞机 OK 吗
3. 预算上限（含住宿/机票/餐/活动）
4. 主题或情绪（自驾爽 / 国家公园 / 小镇文艺 / 美食 / 看雪/海/沙漠）
5. 已去清单（避免推到去过的）

**Forbidden in Stage 1**: 餐厅口味、酒店品牌、车型、保险——这些有合理默认或 Stage 6 落地时再确认。Asking these wastes Kevin's time.

→ Detailed question phrasing & defaults: `references/stage1-intake.md`

## Stage 2 · Seasonal & Permit Hard Constraints

Before generating any plan, eliminate the impossible. Hard gates that have killed trips:

- 国家公园 / 公路**当年开放时间**（NPS.gov + 州交通局官方）
- Timed Entry / Permit / 抽签管制（Arches, Yosemite Valley, Half Dome…）
- 积雪 / 闭路 / 极端天气（最近 2 周一手实测优先 E3）
- 不可逆的"今晚要不要抢票" deadline

Output a **gate report**:

```
✅ Possible: ...
❌ Blocked this trip: <X> 因为 <hard reason> [src: ..., E3]
⏰ Deadline action: <Y> 必须 <date before> 抢票
```

→ Detailed gate playbook + canonical sources: `references/stage2-constraints.md`

## Stage 3 · Research — 小红书 first ⭐ (重中之重)

**Order matters. Deviate at your own risk.**

### 3a · Pre-flight

```bash
opencli doctor 2>&1 | grep -i extension
opencli xiaohongshu --help >/dev/null 2>&1
```

Both must succeed. If either fails → trigger the warning protocol from the top of this file. Do not proceed with degraded mode without Kevin's explicit OK.

### 3b · Search matrix (per candidate destination)

For **each destination** floated in Stage 1/2, search **all four** keyword patterns:

| Pattern | Example |
|---------|---------|
| `<地名> 攻略` | `Moab 攻略` |
| `<地名> N天` | `Moab 4天` |
| `<地名> 踩坑` / `避雷` | `Moab 踩坑` |
| `<地名> <月份>` | `Moab 5月` |

Per pattern: pull ≥ 30 notes initially. Aggregate → ~120 notes before filtering.

### 3c · Quality filter (mandatory, do not skip)

Drop notes that fail any of these:

- 点赞 < 100 (relax to < 50 only if total pool < 60 notes)
- 发布 > 18 个月前 (季节性信息 > 12 个月直接弃)
- 纯图无文 / 纯营销 CTA / 同质标题党
- 无图

Then **rank** by:
- 含 GPS / 具体路线 / 时间表 → +3
- 评论 ≥ 30 → +2
- 含 "踩坑" / "教训" / "避雷" → +2 (negative knowledge is gold)
- 多日游 timeline 完整 → +2

Keep **≥ 15 精读 / 目的地** after filter+rank.

### 3d · Deep extract + image vision识别 (教训 #7)

For each kept note:

```bash
opencli xiaohongshu note-full <note_id>     # full body
opencli xiaohongshu comments <note_id>      # high-signal user Q&A
```

**Download every image** (not just `_1.jpg`) to `projects/<trip-slug>/images/<region>/<note_id>/`. Then run `image_tool` per note (batched: pass 5-9 images in one call) to extract: caption / subject / usable=(hero|gallery|detail|skip) / location_hint. Write to `_meta.json` per note.

**Why this matters**: TX trip 2026-04-26 downloaded 383 images, used 37, wasted 346. Worse, the 37 used were not vision-checked — wrong-subject images ended up in wrong sections. This skill exists partly to prevent that.

Every claim entering `research.md` must have `[src: xhs @<author> <like_count>赞, E3]` anchored.

→ Subagent dispatch templates + filter recipes + vision识别 workflow: `references/stage3-xhs-research.md`

## Stage 4 · Option Branches (from materials, not vibes)

Do **not** invent A/B/C from thin air. Cluster from Stage 3 corpus:

- **Anchor spots**: must-do items appearing in ≥ 8 high-quality notes
- **Decision splits**: items where notes disagree (A 群说好 / B 群说踩坑) → flag as choice points
- **Time-window unique**: things only this season offers (花期 / 火车机位 / 新开放区域)

Each branch = `<主题> · <signature anchors> · <成本范围> · <一句反对>`.

Always include exactly **one recommendation** with reasoning ≥ 3 xhs sources cited (USER.md anti-pattern #2 — never offer a menu without a pick).

→ Branch synthesis & cost estimation patterns: `references/stage4-options.md`

## Stage 5 · Output + Optional Public Deploy

### Standard project structure

```
projects/<trip-slug>/
├── plan.html           # Single-page comparative brief
├── research.md         # Full research with [src:..., E?] on every claim
├── images/             # All downloaded, no CDN refs
└── dist/               # Deploy artifact (mirrors plan.html + images)
```

Use `assets/templates/plan.html` as starting point. It is the trimmed boilerplate from trip-apr30.

### Subagent rule (HTML drafting)

When delegating HTML write to a subagent:

1. Prompt **must** end with: `Last step = run scripts/verify-build.sh and report DONE-VERIFIED only after it returns 0`
2. After completion event, **main session must independently verify** before announcing to Kevin:

```bash
bash scripts/verify-build.sh projects/<trip-slug>
```

This checks: `</body>` & `</html>` present, all `src=` images resolvable, file size sanity, dist/ in sync.

**Never** translate a subagent completion event directly to Kevin without this check (MEMORY #31).

### Public deploy (capability-gated)

If `public-deploy-cloudflare` is `ready`:

```bash
bash scripts/deploy-cf.sh <trip-slug>
```

Internally: `wrangler pages project create` (idempotent), then `wrangler pages deploy dist/ --project-name <slug> --branch main`. Writes `robots.txt` disallow before deploy.

If `degraded` / `missing`: produce only local `plan.html` and tell Kevin "本地可看，公网没部署。装了 wrangler 后 `bash scripts/deploy-cf.sh` 一键补"。

→ Deploy + alternative providers (vercel, netlify, gh-pages): `references/stage5-deploy.md`

## Stage 6 · Booking SOP (after Kevin picks)

Each region has a follow-up template:

- Air + car: 机票筛选关键词 + 租车类型（4WD vs 2WD 取决于公路）+ 同行 driver license check
- Stay: Airbnb 关键词 + 距核心景点车程 + 退订政策 + 厨房需求
- Activities: Timed-entry 抢票时间表 + permit 申请窗口 + 装备清单
- Day-of: 紧急联系 / 信号死区 / 高反 / 微缩冰爪等

→ Region-typed SOP: `references/stage6-booking.md`

## Capability Dependencies

| Capability | Required for | Doctor key |
|-----------|--------------|-----------|
| `opencli xiaohongshu` (Chrome Bridge Ext v1.0.2+) | Stage 3 first-class research | `xiaohongshu-deep-research` |
| `wrangler` + Cloudflare account | Stage 5 public deploy | `public-deploy-cloudflare` |
| `firecrawl` | Stage 3 fallback + Stage 2 official sources | always-on (built into OpenClaw) |
| `web_search` | Stage 2 + Stage 3 fallback | always-on |

Run `scripts/doctor.sh` to check all of them. The doctor prints `setup` instructions for each missing capability.

## Lessons Baked-In (4/23 trip-apr30 + 4/26 trip-may-tx5 retrospectives)

These are the specific anti-patterns this skill exists to prevent. Do not regress.

1. **第一个 subagent 漏用 opencli** → Stage 3 hardcoded "xhs first, doctor before fallback"
2. **3 subagents 里 2 个 HTML 尾部被截断** → `verify-build.sh` five-check + main-session verify rule
3. **CF Pages 首次 deploy 报 Project not found** → `deploy-cf.sh` does `project create` (idempotent) before `deploy`
4. **方案分支凭空生成** → Stage 4 must cluster from Stage 3 corpus, never bypass research
5. **Stage 1 抛 5 选 1 让 Kevin 挑** → 强制 single recommendation with reasoning (USER.md #2)
6. **图片用 xhs CDN 直链** → Stage 3 mandates local download, dist/ self-contained
7. **图不对版 + 346/383 张下载被浪费 (TX trip)** → Stage 3f vision识别强制 + Stage 5 Highlights gallery + verify-build.sh 第 5 项 alt+_meta.json+gallery 检查

Full retrospective: `references/lessons.md`

## Quick Reference

| Stage | Key playbook | Key script |
|-------|-------------|-----------|
| 1 | `references/stage1-intake.md` | — |
| 2 | `references/stage2-constraints.md` | — |
| 3 | `references/stage3-xhs-research.md` | `scripts/xhs-search-matrix.sh` |
| 4 | `references/stage4-options.md` | — |
| 5 | `references/stage5-deploy.md` | `scripts/verify-build.sh`, `scripts/deploy-cf.sh` |
| 6 | `references/stage6-booking.md` | — |

Templates: `assets/templates/plan.html`, `assets/templates/research.md`
