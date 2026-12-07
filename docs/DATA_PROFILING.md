# PLAVE YouTube Analytics - Data profiling

Queries and full results of the profiling checklist. Summary in [DASHBOARD_PLANNING.md](DASHBOARD_PLANNING.md) section 1.4;
section numbers (1.2, 1.3), metric IDs (P1, V3 …), questions (Q1d, Q2) and Insights candidates below refer to that document.

Run in DBeaver with the `powerbi_reader` account (read-only). A Supabase session is in UTC, so every query converts to Vietnam time explicitly (`AT TIME ZONE`, `snapshot_ts_local` or `published_date_key`). Fill in the **Result** line under each query when you run it.

These queries are for exploration only; no views are created (per project rules). The official logic will live in DAX.

## Snapshots and runs

**a. Hours with data and the largest gaps**

Measured on `fact_channel` (1 row per hour with data), not `run_log`, which can have 2 rows for the same hour.
```sql
-- Coverage
SELECT COUNT(*) AS hours_with_data,
       EXTRACT(EPOCH FROM MAX(snapshot_ts) - MIN(snapshot_ts))::int / 3600 + 1 AS hours_expected
FROM plave.fact_channel;

-- Largest gaps
SELECT snapshot_ts AT TIME ZONE 'Asia/Ho_Chi_Minh' AS snapshot_vn,
       snapshot_ts - LAG(snapshot_ts) OVER (ORDER BY snapshot_ts) AS gap
FROM plave.fact_channel
ORDER BY gap DESC NULLS LAST
LIMIT 20;
```
**Result (2026-12-07):** 385 of 420 hours (91.7%), from 2026-11-20 00:00 to 2026-12-07 11:00 Vietnam time. Every gap longer than 1h is on 2026-11-20–21 (9h, 9h, 7h, 5h × 3: GitHub `schedule` dropping runs before cron-job.org took over), plus one missed hour on 2026-11-25 23:00. Since 2026-11-22: 1 missed hour in total.

**b. Hours with more than one run**
```sql
SELECT snapshot_ts AT TIME ZONE 'Asia/Ho_Chi_Minh' AS snapshot_vn,
       COUNT(*) AS runs,
       string_agg(coalesce(trigger_source, '?') || ':' || status, ', ' ORDER BY run_id) AS detail
FROM plave.run_log
GROUP BY snapshot_ts
HAVING COUNT(*) > 1
ORDER BY snapshot_ts DESC;
```
**Result (2026-12-07):** 41 hours have 2 runs, all `success`: almost always the cron-job.org `workflow_dispatch` plus the backup `schedule` (once with a `local` run, once two `workflow_dispatch`). All 426 runs are `success` (35 full, 391 hourly): no `partial`, `failed` or `running` so far.

**c. How late after the hour the data is fetched** (basis for using `fetched_at` in 1.3)

Channel fetch time; video batches follow within seconds to a minute.
```sql
SELECT percentile_cont(ARRAY[0.5, 0.9, 0.99]) WITHIN GROUP (
           ORDER BY (EXTRACT(EPOCH FROM fetched_at - snapshot_ts) / 60)::float8
       ) AS delay_min_p50_p90_p99,
       MAX(fetched_at - snapshot_ts) AS max_delay
FROM plave.fact_channel;
```
**Result (2026-12-07):** Median 17.6 min after the hour, p90 17.9 min, p99 57.8 min, max 59.7 min: the :17 trigger, with a small late tail. Confirms that elapsed time must come from `fetched_at` (1.3).

**d. Snapshots per video per day, by fetch group**

Grouped by how the video is actually fetched: hourly (≤ 30 days old or Official M/V) or on full runs only. Grouping by `tier` alone would mix old M/Vs (~24/day) with other old videos (~2/day). The go-live day and today are excluded (incomplete).
```sql
SELECT f.date_key,
       CASE WHEN f.tier = 'recent' OR c.category_name = 'Official M/V'
            THEN 'hourly' ELSE 'full run only' END AS fetch_group,
       COUNT(*)::numeric / COUNT(DISTINCT f.video_id) AS snaps_per_video
FROM plave.fact_video f
JOIN plave.dim_video v USING (video_id)
JOIN plave.dim_category c USING (category_id)
WHERE f.date_key > 20261119
  AND f.date_key < to_char(now() AT TIME ZONE 'Asia/Ho_Chi_Minh', 'YYYYMMDD')::int
GROUP BY 1, 2
ORDER BY 1, 2;
```
**Result (2026-12-07):** Full-run-only videos: exactly 2.00 per day, every day. Hourly group: 22.5–24 per video per day since 2026-11-26. Lower before that, for two reasons: the cron gaps of 2026-11-20–21, and **Official M/Vs older than 30 days were fetched only on full runs (2 a day) until the always-fetch rule went live on 2026-11-25 around 10:00 Vietnam time** (commit 145d087; 17 M/Vs × 24 = 408 rows a day from 2026-11-26). → Hourly M/V data (Q1d, V3) starts on 2026-11-25; before that M/V values are 12-hourly.

**e. Hourly coverage of videos published since go-live** (is velocity data usable?)

Snapshots in each video's first 7 days vs the hours that have passed (capped at 168).
```sql
SELECT v.video_id, left(v.title, 40) AS title,
       v.published_at AT TIME ZONE 'Asia/Ho_Chi_Minh' AS published_vn,
       COUNT(f.video_id) AS snapshots_first_7d,
       LEAST(168, FLOOR(EXTRACT(EPOCH FROM now() - v.published_at) / 3600))::int AS hours_expected
FROM plave.dim_video v
LEFT JOIN plave.fact_video f
       ON f.video_id = v.video_id
      AND f.snapshot_ts >= v.published_at
      AND f.snapshot_ts <  v.published_at + interval '7 days'
WHERE v.published_at >= '2026-11-19'
GROUP BY v.video_id, v.title, v.published_at
ORDER BY v.published_at DESC;
```
**Result (2026-12-07):** 21 videos published since 2026-11-19. All have a snapshot for every hour since publication (± 1), except the two published before or during the early gaps: 2026-11-19 10:00 (120 of 168, published before go-live) and 2026-11-20 17:00 (148 of 168, the 20 missing hours are the 2026-11-20–21 gaps). → V1–V3 are usable for every video published from 2026-11-21.

## Values

**f. Subscriber steps**

Each run of an unchanged value is one step, so a value that comes back later (1.22M → 1.23M → 1.22M) is a new step instead of being merged.
```sql
WITH s AS (
    SELECT snapshot_ts, subscriber_count,
           subscriber_count IS DISTINCT FROM LAG(subscriber_count) OVER (ORDER BY snapshot_ts) AS changed
    FROM plave.fact_channel
), g AS (
    SELECT *, SUM(changed::int) OVER (ORDER BY snapshot_ts) AS step
    FROM s
)
SELECT step, subscriber_count,
       MIN(snapshot_ts) AT TIME ZONE 'Asia/Ho_Chi_Minh' AS from_vn,
       MAX(snapshot_ts) AT TIME ZONE 'Asia/Ho_Chi_Minh' AS to_vn,
       COUNT(*) AS snapshots
FROM g
GROUP BY step, subscriber_count
ORDER BY step;
```
**Result (2026-12-07):** One step only: 1,220,000 in all 385 snapshots (18 days). Daily subscriber change is meaningless; V5 by month is the only use.

**g. NULLs and special values in each video's latest snapshot**
```sql
SELECT COUNT(*) AS videos,
       COUNT(*) FILTER (WHERE f.view_count IS NULL)    AS views_null,
       COUNT(*) FILTER (WHERE f.like_count IS NULL)    AS likes_hidden,
       COUNT(*) FILTER (WHERE f.comment_count IS NULL) AS comments_off,
       COUNT(*) FILTER (WHERE v.duration_sec IS NULL)  AS duration_null,
       COUNT(*) FILTER (WHERE v.duration_sec = 0)      AS duration_zero
FROM (
    SELECT DISTINCT ON (video_id) *
    FROM plave.fact_video
    ORDER BY video_id, snapshot_ts DESC
) f
JOIN plave.dim_video v USING (video_id);
```
**Result (2026-12-07):** 1,855 videos: no NULL views, no hidden likes, no disabled comments, no NULL or 0 duration. The NULL rules (2.1.1) exclude nothing today but stay in place.

**h. View drops over the whole history** (checks the drop size given in 1.3)

Compares each row with the latest earlier non-NULL value, the same rule as `is_view_drop`.
```sql
WITH d AS (
    SELECT video_id, view_count,
           LAG(view_count) OVER (PARTITION BY video_id ORDER BY snapshot_ts) AS prev
    FROM plave.fact_video
    WHERE view_count IS NOT NULL
)
SELECT COUNT(*) AS drops,
       COUNT(DISTINCT video_id) AS videos,
       MAX(prev - view_count) AS max_drop,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY prev - view_count) AS median_drop
FROM d
WHERE view_count < prev;
```
**Result (2026-12-07):** 1,815 drops on 547 videos; median 3 views, max 480. The "≤ 200" in 1.3 was too low: updated.

**i. Are hourly view updates smooth?** (YouTube may update views in batches → jagged hourly deltas)
```sql
SELECT snapshot_ts_local, view_count,
       view_count - LAG(view_count) OVER w AS delta,
       fetched_at - LAG(fetched_at) OVER w AS elapsed
FROM plave.fact_video
WHERE video_id = '<id of a recent video>'
WINDOW w AS (ORDER BY snapshot_ts)
ORDER BY snapshot_ts;
```
**Result (2026-12-07):** Video picked: `VyKCJUkx7MY` (Shorts - General, Advent Calendar DAY 3, published 2026-12-03 10:00 Vietnam time). Hourly deltas are jagged: the count sometimes freezes for 1–3 hours and catches up later (2026-12-04 06:00–08:00 stuck at 30,900, then +167; 0 at 19:00 on two days). Elapsed time is not always 1h: in full runs this video was fetched 20–40 min later than usual (e.g. 1:41 then 0:18). → V3 must divide by elapsed `fetched_at` time (as defined) and will still show zeros and spikes: read it over several hours, not hour by hour.

## Catalog

**j. Videos in `dim_video` vs the channel's `video_count`** (checks 1.2)

`videos_in_last_full_run` = videos still public at the last successful full run.
```sql
SELECT (SELECT COUNT(*) FROM plave.dim_video) AS videos_in_dim,
       (SELECT video_count FROM plave.fact_channel
         ORDER BY snapshot_ts DESC LIMIT 1) AS channel_video_count,
       (SELECT COUNT(*) FROM plave.fact_video
         WHERE snapshot_ts = (SELECT MAX(snapshot_ts) FROM plave.run_log
                              WHERE run_type = 'full' AND status = 'success')) AS videos_in_last_full_run;
```
**Result (2026-12-07):** 1,855 in `dim_video` = channel `video_count` 1,855; 1,852 in the last successful full run (the rest were published after it). No video is missing.

**k. Category distribution and time coverage**
```sql
SELECT c.category_name, COUNT(*) AS videos,
       MIN(v.published_date_key) AS first_pub,
       MAX(v.published_date_key) AS last_pub
FROM plave.dim_video v
JOIN plave.dim_category c USING (category_id)
GROUP BY c.category_name
ORDER BY videos DESC;
```
**Result (2026-12-07):** First upload 2022-07-28 (before debut). Largest: Shorts - General 550, Shorts - Clip 333, Live 298, Shorts - Promo 180, Highlight 115; smallest: Official Audio 11, PL:SENT 9. Series that ended: LASSGO PLAVE (last 2025-02-25), PL:RADIO (2025-07-28), Shorts - Clip (2025-08-13). Latest Live: 2026-11-17.

**l. Monthly posting frequency (Vietnam time) — draft for Q2**

Months with no video are not listed, and the current month is incomplete.
```sql
SELECT v.published_date_key / 100 AS yyyymm,
       c.category_name, COUNT(*) AS videos
FROM plave.dim_video v
JOIN plave.dim_category c USING (category_id)
GROUP BY 1, 2
ORDER BY 1, 2;
```
**Result (2026-12-07):** 2022-08 has no upload and no row, so P1's "0, not blank" rule is needed. Median videos per complete month: 2023 24, 2024 51.5, 2025 46, 2026 (Jan–Nov) 28. Three regimes: ~20–30 a month until 2024-05; 44–83 from 2024-06 to 2025-07 (median 56, the Shorts - Clip era); since 2025-08 median 27 (15 in 2025-08), with comeback months at 82 (2026-04, 2026-10). By year: Live 104 (2023) → 69 → 50 → 59; Shorts - Promo 10 (2024) → 49 → 116; Cover 30 (2024) → 7 → 7; Highlight 40 (2025) → 9 (2026).

**m. Classification check:** randomly sample ~10 videos per category, read the titles, mark correct/incorrect. Record the error rate and edge cases (Shorts without hashtags, Premieres, live highlights). This is good evidence of quality for the portfolio.
```sql
SELECT category_name, video_id, title
FROM (
    SELECT c.category_name, v.video_id, v.title,
           ROW_NUMBER() OVER (PARTITION BY v.category_id ORDER BY random()) AS rn
    FROM plave.dim_video v
    JOIN plave.dim_category c USING (category_id)
) s
WHERE rn <= 10
ORDER BY category_name;
```
**Result (2026-12-07):** 150 videos (10 per category; random, so a re-run gives another sample). **0 clear errors.** Edge cases, all a matter of definition: concert highlights in Highlight (not cut from lives, see p); a 24s KCON challenge with no hashtag in Other (known limit, SPEC §7); the 180 VR version of a Special Video in Other; LASSGO PLAVE previews ("COMING SOON", "예고") in Shorts - Clip; challenges on PLAVE's own songs (Dash, Pump Up The Volume!) in Shorts - General rather than Shorts - Promo.

**n. Publish time vs stream start** (is `published_at` the right posting date for lives? P1, P6, P8)

If the median difference is more than a few hours, lives should be dated by `actual_start_time` on page 2.
```sql
SELECT c.category_name, COUNT(*) AS videos,
       percentile_cont(0.5) WITHIN GROUP (
           ORDER BY EXTRACT(EPOCH FROM v.actual_start_time - v.published_at) / 3600
       ) AS median_hours_publish_to_start
FROM plave.dim_video v
JOIN plave.dim_category c USING (category_id)
WHERE v.actual_start_time IS NOT NULL
GROUP BY c.category_name
ORDER BY videos DESC;
```
**Result (2026-12-07):** For Live (297) and PL:RADIO (45), `published_at` is **after** the stream start, by a median 2.6h / 2.4h (p90 2.2h), i.e. roughly when the stream ends; one Live was published 110h after it started. So 73 Lives and 4 PL:RADIO (~23%) get the next Vietnam date. For Premieres (LASSGO PLAVE, Official M/V, Promo …) `published_at` equals `actual_start_time` exactly. → Keep `published_at` for page 2: a one-day shift on about a quarter of lives barely moves monthly counts and median gaps, the upload-hour heatmap was cut, and live hours (P5) already use `actual_start_time` / `actual_end_time`.

**o. Shorts per quarter by Shorts category** (is the end of Shorts - Clip real, or only the end of show hashtags? Insights candidate 1)
```sql
SELECT d.year, d.quarter,
       COUNT(*) FILTER (WHERE c.category_name = 'Shorts - Clip')    AS clip,
       COUNT(*) FILTER (WHERE c.category_name = 'Shorts - Promo')   AS promo,
       COUNT(*) FILTER (WHERE c.category_name = 'Shorts - General') AS general,
       COUNT(*)                                                      AS total_shorts
FROM plave.dim_video v
JOIN plave.dim_category c USING (category_id)
JOIN plave.dim_date d ON d.date_key = v.published_date_key
WHERE c.category_name IN ('Shorts - Clip', 'Shorts - Promo', 'Shorts - General')
GROUP BY d.year, d.quarter
ORDER BY d.year, d.quarter;

-- Titles around the change, read by hand
SELECT v.published_at AT TIME ZONE 'Asia/Ho_Chi_Minh' AS published_vn,
       c.category_name, v.title, 'https://youtu.be/' || v.video_id AS link
FROM plave.dim_video v
JOIN plave.dim_category c USING (category_id)
WHERE c.category_name IN ('Shorts - Clip', 'Shorts - General')
  AND v.published_date_key BETWEEN 20250801 AND 20251130
ORDER BY v.published_at;
```
**Result (2026-12-07):** Shorts - Clip exists only from 2024 Q2 to 2025 Q3. In 2025 Q4 it falls to 0 while total Shorts stays flat (65 → 67), so the counts alone cannot tell a real stop from a change in titles. Titles of Aug–Nov 2025 read by hand: the last Shorts cut from PL:RADIO and from lives are on 2025-08-05 and 2025-08-13; after that, no Short has the clip title format (a Korean caption of a live moment, a show hashtag, no member hashtags, posted 13:00–14:00 Vietnam time). Later Shorts are dance challenges (often with artists from other groups), Sanrio BBUU collaborations and promo, all with member hashtags. → **The stop is real.** Total Shorts fell from ~120 per quarter (2024 Q3, 2025 Q1) to ~65 (2025 Q3–Q4) and 37 in 2026 Q1, before Shorts - Clip ended. The channel already had Shorts in 2022 Q3, before debut. Side finding: 2 tour Shorts are in Shorts - General, because the keyword `asia tour` does not match the hashtag `#2025_PLAVE_Asia_Tour`; accepted, not fixed.

**p. Highlights per quarter** (the highlight half of Insights candidate 1)
```sql
SELECT d.year, d.quarter, COUNT(*) AS highlights
FROM plave.dim_video v
JOIN plave.dim_category c USING (category_id)
JOIN plave.dim_date d ON d.date_key = v.published_date_key
WHERE c.category_name = 'Highlight'
GROUP BY d.year, d.quarter
ORDER BY d.year, d.quarter;
```
**Result (2026-12-07):** 5–15 per quarter from 2022 Q4 to 2025 Q3, then 2, 1, 5, 0, 3. Titles since 2025-04 read: the weekly series (`(SUB) [하이라이트] …｜PLAVE Highlight Clip`, 9–19 min, almost every Friday) ends on **2025-08-18**. Since then the category only has song clips from comeback lives (2–6 min), the 3rd anniversary live and concert highlights. → The weekly highlights from lives stopped in the same week as the live-cut Shorts (o). Note: concert highlights (Asia / World Tour) also land in Highlight although they are not cut from lives.

**Channel vs video views (checked 2026-12-01):** the pipeline misses no videos (1,843 in playlist = API = DB), yet summed public video views are a stable ~78.5% of `fact_channel.view_count` (757.9M vs 965.7M, ~21.5% gap). The gap most likely comes from deleted/private videos still counted at channel level (not verifiable with an API key), so total views KPI = summed latest video views, and channel views are reference only.
