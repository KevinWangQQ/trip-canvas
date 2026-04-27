# {{TRIP_TITLE}} · Research

> Generated: {{GENERATED_AT}}  
> Date range: {{DATE_RANGE}}  
> Party: {{PARTY_SIZE}} from {{ORIGIN}}  
> Budget: {{BUDGET_RANGE}}

## Effort Manifest

- xhs `opencli xiaohongshu search` runs: {{XHS_SEARCH_COUNT}}
- xhs notes pulled (raw): {{XHS_NOTES_RAW}}
- xhs notes kept after quality filter: {{XHS_NOTES_KEPT}}
- xhs note-full extractions: {{XHS_DEEP}}
- xhs images downloaded: {{IMAGES_COUNT}}
- firecrawl_scrape calls: {{FIRECRAWL_COUNT}}
- web_search calls: {{WEB_SEARCH_COUNT}}
- Time spent: ~{{MINUTES}}min

## Stage 2 · Seasonal & Permit Gates

### ✅ Possible
- {{POSSIBLE_1}} [src: {{SRC_POSSIBLE_1}}, E3]

### ❌ Blocked this trip
- {{BLOCKED_1}}: {{REASON_BLOCKED_1}} [src: {{SRC_BLOCKED_1}}, E3]

### ⏰ Time-sensitive actions
- {{DEADLINE_1}}: 必须 {{DEADLINE_DATE_1}} 之前 {{DEADLINE_ACTION_1}}

### ⚠ Soft warnings
- {{SOFT_1}} [src: xhs @{{AUTHOR}} {{LIKES}}赞, E3]

---

## Stage 3 · Destination Research

### Destination: {{DEST_1_NAME}}

**Anchor spots** (出现在 ≥ 8/15 高质量笔记):

#### {{ANCHOR_1_NAME}}
- 实测 highlight: {{ANCHOR_1_HIGHLIGHT}} [src: xhs @{{A1}} {{L1}}赞, E3]
- 时间窗口建议: {{ANCHOR_1_TIME}} [src: xhs @{{A2}} {{L2}}赞, E3]
- 路线/GPS: {{ANCHOR_1_ROUTE}} [src: xhs @{{A3}} {{L3}}赞, E3]
- 踩坑: {{ANCHOR_1_PITFALL}} [src: xhs @{{A4}} {{L4}}赞, E3]

#### {{ANCHOR_2_NAME}}
...

**Decision splits**:

##### {{SPLIT_1_TITLE}}
- Pro: {{SPLIT_1_PRO}} [src: xhs ×N notes, E3]
- Con: {{SPLIT_1_CON}} [src: xhs ×M notes, E3]
- 小K 倾向: {{SPLIT_1_LEAN}} (with reasoning, [my take, E0+])

**Time-window unique** (本季独家):
- {{UNIQUE_1}} [src: ..., E?]

### Destination: {{DEST_2_NAME}}
...

---

## Stage 4 · Branch Synthesis

### 方案 A · {{BRANCH_A_THEME}}

- **Anchors**: {{BRANCH_A_ANCHORS}}
- **Signature**: {{BRANCH_A_SIGNATURE}} (本季独家)
- **Decision points**: {{BRANCH_A_DECISIONS}}
- **Cost**: {{BRANCH_A_COST_LOW}}-{{BRANCH_A_COST_HIGH}}
- **反对理由**: {{BRANCH_A_OBJECTION}}

### 方案 B · {{BRANCH_B_THEME}}
...

### 小K 推荐: 方案 {{REC}}

理由:
1. {{REC_REASON_1}} [src: {{REC_SRC_1}}]
2. {{REC_REASON_2}} [src: {{REC_SRC_2}}]
3. {{REC_REASON_3}} [src: {{REC_SRC_3}}]

有异议告诉我，否则我按方案 {{REC}} 进 Stage 5 出 plan.html。

---

## Notes & Methodology

- All xhs claims use `[src: xhs @<author> <like_count>赞, E3]` per AGENTS.md research integrity protocol.
- E levels: E3 = 官方 + 高赞 xhs; E2 = 一般博客 / 无赞数 xhs; E1 = aggregator; E0 = my take.
- 所有图片本地下载到 `images/`，无外链 xhs CDN URL（教训 #5）。
- subagent dispatch verified via `scripts/verify-build.sh` per 教训 #2.
