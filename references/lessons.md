# Lessons baked into trip-canvas

Source: 2026-04-23 trip-apr30 retrospective (memory/working-buffer.md, MEMORY #31/#32/#34).

The skill exists to prevent regression on these specific failures.

## #1 First subagent skipped opencli xiaohongshu entirely

**What happened**: Kevin had打通 `opencli xiaohongshu` (Chrome Bridge Extension v1.0.2) on 2026-04-15. On 4-23 I dispatched `trip-apr30-research` subagent with a task prompt that listed only `firecrawl_search` + `web_fetch`. Subagent hit xhs login-wall, honestly wrote "小红书没爬到" in research.md, fell back to aggregator sites. Kevin saw it and asked "又不通了？" — surface = tool status; deep = "你咋不用我打通的东西".

**Root cause**: I planned tasks thinking "external web crawl" without scanning "what tools has Kevin already wired up".

**Defense in trip-canvas**:
- SKILL.md hardcoded Stage 3 = opencli first
- `scripts/doctor.sh` is the gate — must run before any research
- `references/stage3-xhs-research.md` subagent dispatch template lists tools in priority order
- Anti-pattern explicitly rejected: "xhs is too slow let me try firecrawl first"

## #2 Subagent HTML 大改任务尾部被截断

**What happened**: 3 subagents dispatched for HTML work on trip-apr30. 2 of 3 truncated the HTML in the tail (broken `</div>`, missing `</body>`, footer never written, image refs 404). One subagent wrote `DONE` in its report but the output file was still cut. Token budget hit ceiling before final write.

**Root cause**: I trusted the completion event without verifying file state.

**Defense in trip-canvas**:
- `scripts/verify-build.sh` four-check (closing tags / image refs / citations / dist sync)
- SKILL.md mandates "main session must independently verify before announcing"
- Subagent prompts must end with "Last step = run scripts/verify-build.sh and report DONE-VERIFIED only after it returns 0"
- Anti-pattern explicitly rejected: "subagent said DONE so I'll just relay"

## #3 Cloudflare Pages 首次 deploy 报 Project not found

**What happened**: First-time deploy to CF Pages tried `wrangler pages deploy dist/ --project-name <slug> --branch main` directly. Got "Project not found". Had to interrupt, run `wrangler pages project create <slug> --production-branch main` first, then deploy.

**Root cause**: `wrangler pages deploy` does not auto-create projects — silent for users with existing projects but breaks first-time setup.

**Defense in trip-canvas**:
- `scripts/deploy-cf.sh` always runs project create first (idempotent for existing)
- `references/stage5-deploy.md` documents the create-then-deploy order

## #4 Working-buffer 漏写 + MEMORY 超长 bootstrap 截断

**What happened**: Trip-apr30 session ran 4h42m / 18 turns. AGENTS.md rule says ">30 min OR >20 turns build working-buffer". I missed it. Kevin reminded me at 21:08. Same session, MEMORY.md was 37K and bootstrap truncated to 16K — I lost half my context without noticing.

**Root cause**: Rules that depend on me self-checking are unreliable. Need active triggers.

**Defense (broader, not in this skill but in AGENTS.md self-check)**:
- Every reply self-check: turns count, last working-buffer write, MEMORY.md size
- This is a memory-system issue, trip-canvas can't fix it directly. Mentioned here because trip planning is a typical long-session task that triggers this risk.

## #5 Image hot-linking from xhs CDN

**What happened (related to MKT doc event #30, 4-16)**: Used tmpfiles.org / xhs CDN for images in shared docs. Within 72h links broke. Kevin had to re-explain.

**Root cause**: External image hosts expire / change CORS rules / rate-limit.

**Defense in trip-canvas**:
- Stage 3 mandates local download to `images/`
- `verify-build.sh` checks every `src=` resolves locally
- Stage 5 doc rejects xhs CDN URLs in plan.html

## #6 方案分支凭空生成 (conceptual debt)

**What happened**: Earlier iterations of trip planning offered "Utah / Hawaii / White Sands" as branches before I had any xhs research backing them. They were guesses, just packaged confidently.

**Root cause**: artifact-replaces-work pattern (AGENTS.md research integrity protocol).

**Defense in trip-canvas**:
- Stage 4 must come AFTER Stage 3 (pipeline order)
- Stage 4 instruction: "Branches must come from the Stage 3 corpus. If you find yourself writing 'based on general knowledge of <destination>' you've broken the contract."
- Branch synthesis requires anchor-spot frequency from corpus

## #7 图不对版 + 下载浪费 (教训 #7, 2026-04-27)

**What happened**: trip-may-tx5 项目下载了 **383 张**小红书 detail 图，但 plan.html 只引用了 **37 张**（每个 note 只取 cover `_1.jpg`）。**346 张被浪费**。更糟糕的是，生成时没看过这些 cover 到底拍的是啥——可能“我吃的早餐”被塞进了“奥斯汀蝙蝠桥”章节，Kevin 在生成后发现出错。

**Root cause**: subagent 抓 image 只看路径（每个 note 的 `_1.jpg`）不看内容。`research.md` 里仅有少量 cover 过了 vision 验证（3加千里里点名 40 张处理），剩下几百张 detail 图从未被看过。

**Defense in trip-canvas**:
- Stage 3f 强制每个 note 的所有图走 vision 识别（batched per note）并写入 `_meta.json`：bleu_id / caption / subject tag / usable=hero/gallery/detail/skip / location_hint
- Stage 3g 明禁“拿 `_1.jpg` 当装饰”，必须 subject 与章节主题对应
- Stage 3h 强制“不浪费”：所有 usable≠skip 的图都要出现在 plan.html 或 Highlights 画廊
- Stage 5 必须包含 `<section id="highlights">` 画廊区，根据 _meta.json 生成 caption
- verify-build.sh 第 5 项检查：每个 `<img>` 有 alt / 引用图在 `_meta.json` / Highlights 区段存在

## How to add a new lesson

When a future trip-canvas run fails in a new way:

1. Add a `## #N <one-line title>` section here
2. Document: what happened / root cause / defense
3. Update SKILL.md or relevant `references/stageN-*.md` with the defense rule
4. If the failure is severe (Kevin pushed back twice or it cost a real-money deadline), add to MEMORY.md §反复犯错
