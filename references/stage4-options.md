# Stage 4 — Option Branches (cluster from materials)

Branches must come from the Stage 3 corpus, not from imagination. If you find yourself writing "based on general knowledge of <destination>" you've broken the contract.

## Cluster algorithm (informal)

For each destination's kept-notes pool from Stage 3:

### 1. Anchor spots

Items appearing in **≥ 8 high-quality notes** (high-quality = post-rank top 15). These are the "must-do" for that destination — non-controversial.

Example output:
```
Moab Anchors (出现频次):
- Delicate Arch sunset/sunrise (15/15)
- Mesa Arch sunrise (14/15)
- Canyonlands Island in the Sky (12/15)
- Corona Arch loop (10/15)  ← 5/2 周五 17:00 火车独家
- Dead Horse Point sunset (9/15)
```

### 2. Decision splits

Items where notes meaningfully **disagree**:

- "X 值不值得 detour" — A 群说必去 / B 群说浪费时间
- "在 base town stay 还是分散" — 有不同实测体验
- "Drive 这条 road 4WD 必要 vs 2WD OK" — 路况报告冲突

These become **decision points** in plan.html — Kevin needs to pick.

Example output:
```
Decision Splits:
1. Mesa Arch sunrise vs sleep in
   - Pro (8 notes): "彻底改变 Moab 印象" / "30min 排队但值"
   - Con (5 notes): "黑乎乎一个人不安全" / "我们 6am 到全是脚架挤不进"
   - 建议: 取决于同行人是否能接受 4:30 起床
2. Shafer Trail (4WD) 走不走
   - Pro (4 notes): "比 Mesa Arch 还震撼" / "标 4WD 实际 2WD 高底盘 OK"
   - Con (3 notes): "下雨后绝对别走" / "悬崖路面不适合恐高"
   - 建议: 看 day-of 天气
```

### 3. Time-window unique

Items only this season offers — these become competitive advantages of going **now**:

```
Time-window for 4 月底 - 5 月初 Moab:
- Corona Arch 周五 10:30/17:00 火车通过 (Potash 周末停运)
- Arches Timed Entry 7am 前 / 4pm 后免预约
- 沙漠白天 70-80°F 完美徒步温度，summer 105°F+ 不能走
- Cottonwood 河谷新绿 (winter 全枯)
```

## Branch synthesis

After clustering all destinations, write each branch as:

```
方案 <X> · <主题一句话>
  Anchors: <top 3-4 anchor spots>
  Signature: <最独家 1-2 个>
  Decision points: <list of splits to resolve later>
  Cost ballpark: $<low>-$<high> (含/不含机票)
  反对理由 (一句话): <why someone might NOT pick this>
```

## Mandatory: one recommendation

Per USER.md anti-pattern #2 — never offer Kevin a menu without your pick.

```
小K 押 <X>，理由：
1. <reason backed by ≥ 3 xhs sources [src: ...]>
2. <reason backed by ≥ 3 xhs sources [src: ...]>
3. <time-window argument backed by stage 2 finding>
有异议告诉我，否则我按方案 <X> 进 Stage 5。
```

Wait for explicit OK or correction before Stage 5. **Don't generate three flavors of HTML "to give Kevin choice" — that's the menu anti-pattern.**

## Cost estimation breakdown

For each branch's `$<low>-$<high>` use:

| Component | How |
|-----------|-----|
| Round-trip flight | Google Flights snapshot for the date range, low = best, high = mid-tier non-stop |
| Rental car | Costco Travel or Turo recent quotes for the airport+dates+vehicle class |
| Lodging | Average of 3 Airbnb / 2 hotel options near base town for stay nights |
| Food | $40-80/person/day depending on theme (国家公园 lower, city/foodie higher) |
| Activities | Permits, timed-entry, boat/cog rail tickets, gear rental |

Always say "ballpark" — Kevin doesn't need to-the-dollar accuracy at this stage.
