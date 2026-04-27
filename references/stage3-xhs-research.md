# Stage 3 — Xiaohongshu Deep Research (重中之重)

This is the highest-leverage stage. **Do not skip or shortcut.** Trip-apr30's biggest failure was a subagent that bypassed opencli and fell back to firecrawl, losing ~50% first-hand intel and all original photos.

## Pre-flight (must run, must pass)

```bash
opencli doctor 2>&1 | grep -iE "extension|xiaohongshu"
opencli xiaohongshu --help >/dev/null 2>&1 && echo "✅ subcommand registered"
opencli xiaohongshu search "测试" --limit 1 --json | head -1
```

If any fails → trigger the warning protocol from SKILL.md top section. Do **not** proceed to fallback without explicit Kevin OK.

## Search matrix (4 patterns × N destinations)

For **each** candidate destination from Stage 1/2:

```bash
bash scripts/xhs-search-matrix.sh "<destination>" "<month>" 30
```

This runs 4 patterns:

| Pattern | Why |
|---------|-----|
| `<地名> 攻略` | Catches well-organized full guides |
| `<地名> N天` (use trip days) | Catches itineraries matching length |
| `<地名> 踩坑` / `避雷` | Catches **negative knowledge** (often most valuable) |
| `<地名> <月份>` | Season-specific reality |

Aggregate output = **~120 candidate notes per destination** before filtering.

## Quality filter (strict — do not relax without saying so)

Drop any note that fails:

```python
keep = (
  note.likes >= 100                    # signal floor (relax to 50 if pool < 60)
  and note.published_within(months=18)  # 12 months for season-sensitive
  and note.has_images                   # text-only is usually low-effort
  and not note.is_marketing             # CTA-heavy, repeated chains
  and not note.is_clickbait             # 「家人们 不来后悔」类
)
```

## Ranking (after filter)

Score = `likes_score + bonuses`, where bonuses:

- 含 GPS 坐标 / 具体路线 / 时间表 → **+3**
- 评论 ≥ 30 且评论里有 follow-up 问答 → **+2**
- 含 "踩坑" / "教训" / "避雷" / "失败" → **+2** (negative knowledge premium)
- 多日游 完整 timeline (≥ 2 天) → **+2**
- 高赞 (≥ 500 like) → **+2**
- Author has trip-region niche (≥ 5 同区域 notes) → **+1**

Keep **top ≥ 15 per destination** after rank.

## Deep extract (per kept note)

```bash
opencli xiaohongshu note-full <note_id> > tmp/full.txt
opencli xiaohongshu comments <note_id> > tmp/comments.json
```

Comments often contain:
- Real follow-up questions Kevin would ask (use them as a checklist)
- "What about with kids" / "在 X 月去如何" answered by the author
- Other locals correcting the OP

## Image handling — local download + vision识别 mandatory

### 3e · Download all detail images (not just cover)

Each xhs note may have 5-9 images. **Download every one**, not just `_1.jpg` (cover). Use this layout:

```
images/<region>/<note_id>/
  <note_id>_1.jpg   # cover (poster image)
  <note_id>_2.jpg   # detail 1
  ...
  <note_id>_N.jpg   # detail N-1
  _meta.json        # vision-extracted captions per image (see 3f)
```

**Never** reference `xhscdn.com` URLs in `plan.html` or `research.md`. Reasons:
1. xhs CDN URLs expire (教训 #5 / MKT doc tmpfiles event #30)
2. Copy/paste / deploy breaks hot-linked images
3. CF Pages mixed-content & policy issues

### 3f · Vision-tag every downloaded image (NEW — 教训 #7)

**Without this, HTML will randomly place wrong-subject images in wrong sections (TX trip event 2026-04-26).**

Per note (not per image — batch the note's 5-9 images into one `image_tool` call):

```python
# pseudo-call per note
image_tool(
  images=["images/austin/<note_id>/<note_id>_1.jpg", ..., "images/austin/<note_id>/<note_id>_N.jpg"],
  prompt="""For each image (in order), give a JSON object with:
  - filename: file path
  - caption: 1-line CN caption describing what's in the photo (max 30 chars)
  - subject: main subject tag (e.g. "taco" / "cathedral" / "sunset-skyline" / "text-overlay-cover" / "selfie")
  - usable: "hero" (could be section hero) / "gallery" (good for highlights) / "detail" (supports a specific point) / "skip" (text-only screenshot, blurry, selfie)
  - location_hint: any place name visible in the photo or empty
Return a JSON array, one object per input image, in order."""
)
```

Write output to `images/<region>/<note_id>/_meta.json`:

```json
{
  "note_id": "680c0d88...",
  "author": "@xxx",
  "like_count": 1234,
  "images": [
    {"filename": "_1.jpg", "caption": "奥斯汀蝙蝠桥日落", "subject": "sunset-bridge", "usable": "hero", "location_hint": "Congress Ave Bridge"},
    {"filename": "_2.jpg", "caption": "蝙蝠群飞出的瞬间", "subject": "bats-emerging", "usable": "gallery", "location_hint": ""},
    {"filename": "_3.jpg", "caption": "封面文字海报", "subject": "text-overlay-cover", "usable": "skip", "location_hint": ""}
  ]
}
```

### 3g · Image placement rules in plan.html

When plan.html references an image, the placement **must** match the image subject:

- 章节标题图 (hero) → 必须是 `usable: "hero"` 且 `subject` 与章节主题对应
- 章节内 inline 配图 → 必须是该 note 里 `usable: "detail"` 或 `"gallery"` 且 subject 与上下文段落对应
- **禁止**：直接抓 `<note_id>_1.jpg` 当装饰，不看 subject
- **禁止**：用 `usable: "skip"` 的图（文字海报、selfie、模糊）

### 3h · Use ALL kept images (新增需求)

Don't waste images. Every image with `usable: "hero"` / `"gallery"` / `"detail"` should appear **somewhere** in plan.html — either in its right section or in the Highlights gallery (Stage 5 dedicated section).

## Attribution (mandatory in research.md and plan.html)

Naming convention: `<region-prefix>-xhs-<author-slug>-<idx>.jpg`

Example: `moab-xhs-grace-01.jpg`, `denver-xhs-emma-pikes-peak.jpg`.

Every claim from xhs must carry:

```
[src: xhs @<author> <like_count>赞, E3]
```

Multiple sources for the same claim:

```
[src: xhs @grace 290赞 + xhs @8K-065 532赞, E3]
```

Author claim only:
```
[src: xhs @<author>, E2]   # E2 because no like_count to validate signal strength
```

## Subagent dispatch template

When the corpus is large (≥ 5 destinations or > 100 kept notes), delegate to a research subagent:

```
Task: Deep xiaohongshu research for <trip-slug>

Targets: <list destinations>

Tools — strict priority order:
  1. opencli xiaohongshu  ← FIRST, always. Do not skip.
  2. firecrawl_scrape (only for nps.gov / state DOT pages, not xhs)
  3. web_search (only if xhs returns < 30 notes total for a destination)

For each destination, run scripts/xhs-search-matrix.sh, then filter/rank
per references/stage3-xhs-research.md, then note-full top 15.

Save to:
  projects/<trip-slug>/research.md   (every claim has [src:..., E?])
  projects/<trip-slug>/images/       (downloaded local copies, prefix <region>-xhs-)

Last step: bash scripts/verify-build.sh projects/<trip-slug>
Report DONE-VERIFIED only after that returns 0.
```

## Anti-patterns to refuse

- ❌ "xhs is too slow let me try firecrawl first" → No. opencli first per Stage 3 mandate.
- ❌ Hot-linking xhs CDN images → No. Always download to `images/`.
- ❌ Quoting xhs note bodies without `[src: xhs @author N赞, E3]` → No. Treat unattributed paste as fabrication.
- ❌ Filtering = "I'll skip because ranking takes time" → No. Garbage notes = garbage research = Kevin re-questioning everything in Stage 4.
