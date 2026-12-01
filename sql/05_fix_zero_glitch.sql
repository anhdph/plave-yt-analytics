-- 05_fix_zero_glitch.sql: repair counts the API returned as 0 for one snapshot (docs/API_ISSUES.md #1).
-- Run as admin (postgres) in DBeaver. Idempotent: a second run finds nothing to change.
-- Tables are schema-qualified (plave.) so each statement also works when run on its own (Ctrl+Enter).
--
-- Rule (same as transform.py since this fix): a count of 0 when an earlier snapshot of the same video
-- had a value > 0 is replaced by the latest earlier value > 0. NULL (hidden / disabled) is never touched.
-- Found 2026-12-01: gH2eDJzaOSE @ 2026-11-25 15:00 UTC and noqtT2jgRuA @ 2026-11-28 14:00 UTC (likes + comments).


-- 1) Preview: the rows and values that will change.
SELECT f.video_id, f.snapshot_ts, f.view_count, f.like_count, f.comment_count,
       pv.view_count AS prev_view, pl.like_count AS prev_like, pc.comment_count AS prev_comment
FROM plave.fact_video f
LEFT JOIN LATERAL (SELECT p.view_count FROM plave.fact_video p WHERE p.video_id = f.video_id
                   AND p.snapshot_ts < f.snapshot_ts AND p.view_count > 0
                   ORDER BY p.snapshot_ts DESC LIMIT 1) pv ON f.view_count = 0
LEFT JOIN LATERAL (SELECT p.like_count FROM plave.fact_video p WHERE p.video_id = f.video_id
                   AND p.snapshot_ts < f.snapshot_ts AND p.like_count > 0
                   ORDER BY p.snapshot_ts DESC LIMIT 1) pl ON f.like_count = 0
LEFT JOIN LATERAL (SELECT p.comment_count FROM plave.fact_video p WHERE p.video_id = f.video_id
                   AND p.snapshot_ts < f.snapshot_ts AND p.comment_count > 0
                   ORDER BY p.snapshot_ts DESC LIMIT 1) pc ON f.comment_count = 0
WHERE pv.view_count IS NOT NULL OR pl.like_count IS NOT NULL OR pc.comment_count IS NOT NULL
ORDER BY f.snapshot_ts, f.video_id;

-- 2) Fix (one statement per column; each is a no-op once fixed).
BEGIN;

UPDATE plave.fact_video f
SET view_count = (SELECT p.view_count FROM plave.fact_video p WHERE p.video_id = f.video_id
                  AND p.snapshot_ts < f.snapshot_ts AND p.view_count > 0
                  ORDER BY p.snapshot_ts DESC LIMIT 1)
WHERE f.view_count = 0
  AND EXISTS (SELECT 1 FROM plave.fact_video p WHERE p.video_id = f.video_id
              AND p.snapshot_ts < f.snapshot_ts AND p.view_count > 0);

UPDATE plave.fact_video f
SET like_count = (SELECT p.like_count FROM plave.fact_video p WHERE p.video_id = f.video_id
                  AND p.snapshot_ts < f.snapshot_ts AND p.like_count > 0
                  ORDER BY p.snapshot_ts DESC LIMIT 1)
WHERE f.like_count = 0
  AND EXISTS (SELECT 1 FROM plave.fact_video p WHERE p.video_id = f.video_id
              AND p.snapshot_ts < f.snapshot_ts AND p.like_count > 0);

UPDATE plave.fact_video f
SET comment_count = (SELECT p.comment_count FROM plave.fact_video p WHERE p.video_id = f.video_id
                     AND p.snapshot_ts < f.snapshot_ts AND p.comment_count > 0
                     ORDER BY p.snapshot_ts DESC LIMIT 1)
WHERE f.comment_count = 0
  AND EXISTS (SELECT 1 FROM plave.fact_video p WHERE p.video_id = f.video_id
              AND p.snapshot_ts < f.snapshot_ts AND p.comment_count > 0);

-- Re-run the preview query above: it must return 0 rows. Then:
COMMIT;
