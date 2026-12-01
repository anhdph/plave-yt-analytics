# YouTube API issues log

Known problems in the data returned by the YouTube Data API v3 (or by the scheduler around it), with the workaround in place.
Add a new entry when a review finds a new one. Newest first within each status.

| # | Issue | Found | Status |
|---|---|---|---|
| 1 | Count returned as 0 for one snapshot | 2026-12-01 | Workaround in pipeline + data fixed |
| 2 | Small decreases of view / like counts | 2026-12-01 | Accepted (flagged) |
| 3 | Channel subscriberCount rounded, viewCount updated rarely | 2026-12-01 | Accepted (dashboard workaround) |
| 4 | GitHub Actions cron skipped or delayed | 2026-11-20 | Workaround (external trigger) |

---

## 1. Count returned as 0 for one snapshot

**Description.** `videos.list` occasionally returns `likeCount` and `commentCount` as `0` for a video that has thousands of them;
the next hourly call returns the normal value again. `viewCount` in the same response was normal.

**Evidence** (`fact_video`, found in the data review of 2026-12-01):

| video_id | snapshot_ts (UTC) | like_count previous → returned → next | comment_count previous → returned |
|---|---|---|---|
| `gH2eDJzaOSE` (Short) | 2026-11-25 15:00 | 32,601 → **0** → 32,656 | 1,152 → **0** |
| `noqtT2jgRuA` (PL:RADIO) | 2026-11-28 14:00 | 7,760 → **0** | 200 → **0** |

2 rows out of ~51,700 (12 days). Cause unknown (YouTube-side; looks like a stats-backend hiccup, not hidden likes, which come back
as a missing field, i.e. NULL).

**Impact.** Cumulative metrics are turned into deltas in DAX: one 0 creates a drop of −32,601 and then a jump of +32,656,
which breaks daily growth and engagement charts.

**Workaround (since 2026-12-01).**
- `transform.transform_videos`: for `view_count`, `like_count`, `comment_count` (`config.ZERO_GLITCH_FIELDS`), a value of `0`
  while the latest earlier non-NULL value of the same video is `> 0` is stored as that earlier value, and a WARNING is logged:
  `video <id>: like_count = 0 from API, previous 32601; carrying the previous value forward`. `main.py` logs the run total.
- `is_view_drop` is computed after the repair, so a glitch is not counted as a view drop.
- NULL keeps its meaning (hidden / disabled) and is never replaced.
- Existing rows were repaired with `sql/05_fix_zero_glitch.sql` (same rule, idempotent).

**Trade-off.** A count that genuinely goes to 0 (e.g. all comments deleted) is stored as the old value. Very unlikely for this
channel; if it happens, the WARNING repeats every run for that video, which is the signal to review it.

**To watch.** Search the Actions logs for `from API, previous`. If it becomes frequent, consider also recording it in `run_log`.

---

## 2. Small decreases of view / like counts

**Description.** Counts sometimes go down slightly between two snapshots: YouTube recounts / removes invalid views and likes.

**Evidence** (2026-11-19 → 2026-12-01): 1,311 view decreases on 477 videos, at most −200 (mostly Official M/V, e.g.
`4deMcO_LtrQ` 'Island' Special Video −200); 5,277 like decreases, all between −1 and −10.

**Workaround.** None needed. Rows are kept; view decreases are flagged with `fact_video.is_view_drop = true` and a WARNING.
Daily deltas in DAX can be slightly negative for a video with almost no new views — expected.

---

## 3. Channel subscriberCount rounded, viewCount updated rarely

**Description.**
- `channels.list` `subscriberCount` is rounded to 3 significant digits: 1,220,000 for the whole period 2026-11-20 → 2026-12-01.
- `channels.list` `viewCount` is only refreshed every 2–4 days (e.g. 960,578,483 from 2026-11-22 to 11-25, then 962,809,654
  until 11-29), while the sum of video views grows every hour.

**Workaround.** The dashboard computes channel views and view growth as the **sum of video `view_count`** (latest snapshot per
video), not from `fact_channel.view_count`. Subscriber charts are shown with a note that the value is rounded (step-like).

---

## 4. GitHub Actions cron skipped or delayed

**Description.** The hourly `schedule` trigger (`17 * * * *`) fired only ~6 times in 36 hours after enabling (gaps of 5–9 h,
random start minutes). Every run GitHub did create succeeded, so the cause is GitHub dropping scheduled events.

**Workaround (since 2026-11-21 ~10:00 UTC).** An external scheduler calls `workflow_dispatch` every hour at :17. The GitHub
`schedule` trigger is kept as a backup. When both fire in the same hour, the second run overwrites the same `snapshot_ts`
(idempotent upserts), so no duplicates; it only costs ~40 extra quota units.

**Result.** 35 missing hours out of 281 up to 2026-12-01, all but one before the external trigger started
(only 2026-11-25 16:00 UTC missing afterwards). The 12 h full-run rule self-heals the gaps.
