# Stage 2 — Seasonal & Permit Hard Constraints

Goal: eliminate impossible plans **before** doing deep research. Hard gates have killed trips:

- 公路当年不开 (Lassen Highway 89 4 月底 = 闭路)
- Timed Entry 没抢到 (Arches 4-7 月日间 7am-4pm 必须预约)
- Permit 抽签早就截止 (Half Dome / Wave / Coyote Buttes)
- 雪/天气物理性挡住 (Trail Ridge Rd 5 月底前才能开)

## Canonical sources (use these first, in order)

| Source | Use for | Reliability |
|--------|---------|------------|
| `nps.gov/<park-code>/planyourvisit/conditions.htm` | Park road status, permits, current closures | E3 (official, latest) |
| State DOT (e.g. `cotrip.org`, `dot.ca.gov`, `udot.utah.gov`) | Highway closures, scenic byway open dates | E3 |
| `recreation.gov` | Permit availability, lottery deadlines, timed entry | E3 |
| `weather.gov` 7-day forecast | Trip-week weather risk | E3 |
| 小红书最近 2-4 周一手实测 | Snow/ice on trails, parking reality, current closures NPS hasn't updated | E3 (高赞带图实测) |

**Do not** use generic blog aggregators (TripAdvisor, Yelp, ranking sites) for seasonal constraints. Their info lags 6-12 months.

## Gate report format

After Stage 2 research, output exactly this structure to Kevin:

```markdown
## 季节硬约束检查 — <date range>

### ✅ Possible
- <X 目的地>: <core feature> 可行 [src: ..., E3]

### ❌ Blocked this trip
- <Y 目的地>: <hard reason> [src: ..., E3]
  → alternative within same vibe: <Z>

### ⏰ Time-sensitive actions
- <action>: 必须 <YYYY-MM-DD HH:MM> 之前 <抢票/申请/订房>
  - link: <url>

### ⚠ Soft warnings (not blockers, but plan around)
- <X>: <constraint> (e.g. "Bear Lake 4 月还有积雪，必须带 microspikes" [src: xhs @尾音Emma 复活节实测, E3])
```

## Common seasonal traps (US West, 4-9 月)

These have bitten before — always check first:

| Region | Trap | Authoritative check |
|--------|------|---------------------|
| **Lassen NP** | Hwy 89 cross-park closed Nov-late May | `nps.gov/lavo/planyourvisit/conditions.htm` |
| **RMNP (Colorado)** | Trail Ridge Rd closed Oct-late May | `nps.gov/romo/planyourvisit/trail-ridge-road.htm` |
| **Yosemite Valley** | Tioga Pass closed Nov-late May/June; Day-use reservation 4-10 月 | `nps.gov/yose` reservation page |
| **Arches NP** | Timed Entry 4/1-7/6 + 8/28-10/26, 7am-4pm; **outside window免预约** | `nps.gov/arch/planyourvisit/timed-entry-reservations.htm` |
| **Half Dome** | Permit lottery in March for whole year | `recreation.gov` (`Half Dome Permits`) |
| **Wave / Coyote Buttes** | Daily lottery + 4-month-ahead lottery | `recreation.gov` (`Coyote Buttes North`) |
| **Glacier NP Going-to-the-Sun** | Full open mid/late June, vehicle reservation 5-9 月 | `nps.gov/glac` |
| **Mt. Whitney** | May-Oct quotas (lottery March); winter requires permit + ice gear | `recreation.gov` |
| **Death Valley summer** | 5-9 月日间 110°F+，多数 hikes 关闭 | `nps.gov/deva` summer alerts |

## Hard rule: never assume last year's data still holds

Each year, check the **current year's** open dates fresh. NPS pages update yearly. Cross-reference with 小红书 最近 2 周 trip reports if anything seems off.

## Dependency on Stage 3

Soft warnings (snow, parking reality, "this trail's ladders are stuck shut this season") often only surface in xhs notes from the past 2 weeks. So Stage 2 produces a draft gate report; Stage 3's findings may add to soft-warnings list. That's fine — do not block Stage 3 to make Stage 2 perfect.
