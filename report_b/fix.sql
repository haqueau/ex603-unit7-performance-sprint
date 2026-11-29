-- Fix 1 (the main bug): DATE(p.played_at) wraps the indexed column in a
-- function, so the index on played_at can't be used and the planner guesses
-- the row count. Comparing played_at directly to a range fixes both.
-- Same rows: every time on Dec 1-31 is >= Dec 1 and < Jan 1.

-- Fix 2: replace idx_plays_played_at with a covering version that also
-- stores user_id and play_duration_seconds, so the query never reads the
-- table. Dropping the old one avoids two indexes on the same column.
CREATE INDEX IF NOT EXISTS idx_plays_played_at_cover
    ON plays (played_at) INCLUDE (user_id, play_duration_seconds);
DROP INDEX IF EXISTS idx_plays_played_at;
VACUUM ANALYZE plays;

EXPLAIN (ANALYZE, BUFFERS)
SELECT a.account_id, a.name,
       ROUND(SUM(p.play_duration_seconds) / 60.0, 1) AS minutes
FROM   accounts a
JOIN   plays p ON p.user_id = a.account_id
WHERE  p.played_at >= '2025-12-01'
  AND  p.played_at <  '2026-01-01'
GROUP  BY a.account_id, a.name
ORDER  BY minutes DESC NULLS LAST, a.account_id ASC
LIMIT  20;