# Stage 1 — Intake & Smart Questions

## Detail-level scoring rubric

Score the **initial user message** (not later turns) by counting which of these 5 fields is present:

1. **天数 / 日期** — "4 天" / "4/30-5/3" / "下下周三到周日"
2. **出发地 + 同行人 / 交通** — "Irvine 出发 3 个人 Model Y" / "我们家 4 口飞机 OK"
3. **预算上限** — 任何具体数字或区间
4. **主题 / 情绪** — 国家公园 / 自驾 / 美食 / 海岛 / 文艺 / 看雪 / 想躺
5. **已去清单 / 不喜欢** — "Yosemite 去过了"

| Score | Path |
|-------|------|
| 5 / 5 | High → skip to Stage 2 |
| 3-4 / 5 | Medium → ask only the 1-2 missing |
| ≤ 2 / 5 | Low → send the **bundled checklist** (template below) in one message |

## The bundled checklist (Low-detail path only)

Use this exact wording. One message. Don't drip.

```
要做好攻略，你先回我下面 5 个，缺哪个我都没法决策得准：

1. 天数 + 大致日期范围（哪天出发、哪天必须回）
2. 出发地 + 几个人 + 飞机 OK 吗（决定半径）
3. 预算上限（含住宿/机票/餐/活动，给个 ballpark）
4. 这次想要什么 — 国家公园 / 自驾爽 / 小镇文艺 / 美食 / 想看雪/海/沙漠？
5. 已经去过的列一下，避免推到去过的

不用写小作文，每条一句话就行。其他细节（餐厅、酒店品牌、车型）我有合理默认，定方向后再问。
```

## Forbidden in Stage 1

Do **not** ask any of these in the intake round. Either default them or defer to Stage 6:

- 几星酒店 / Airbnb 还是酒店
- 餐厅口味偏好（除非用户主动提）
- 车型偏好（除非要 4WD 路况）
- 保险 / 信用卡 mileage 派系
- 同行的具体口味分歧

## Defaults (apply silently if not specified)

- 行程节奏：每天 1 大景点 + 1-2 小景点 + ≥ 1 小时弹性
- 住宿：核心城镇 1 个 base hotel/airbnb，避免每晚换地方
- 用车：2WD sedan/SUV (Standard rental) 兜底；只有路况要求时升 4WD
- 餐：早晚自理 + 中午景点附近 / 网红打卡店各 1 次
- 起飞日：飞行 + 落地租车合计 ≤ 6h，否则削行程

## Output format for Stage 1

After intake, **before** moving to Stage 2, summarize back:

```
确认一下：
- 天数: <X> · 日期: <YYYY-MM-DD ~ YYYY-MM-DD>
- 起点: <X> · <人数>人 · <交通>
- 预算: $<low>-$<high> (含 / 不含 机票)
- 主题: <theme>
- 排除清单: <已去 / 不想去>

没问题我开始查季节限制。
```

Wait for "嗯" / "go" / similar before Stage 2. If Kevin corrects, re-summarize and confirm again.
