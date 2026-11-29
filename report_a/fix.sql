-- Report A fix: a composite index that starts with user_id, then played_at.
-- user_id = 1 is an equality filter, so it goes first; played_at is the range,
-- so it goes second. track_id is added at the end so the index holds every
-- column the query needs from plays (an Index Only Scan, no table reads).
CREATE INDEX IF NOT EXISTS idx_plays_user_played_track
    ON plays (user_id, played_at, track_id);
ANALYZE plays;

EXPLAIN (ANALYZE, BUFFERS)
SELECT s.song_id, s.title, COUNT(*) AS play_count
FROM   plays p
JOIN   songs s ON s.song_id = p.track_id
WHERE  p.user_id = 1
  AND  p.played_at >= '2025-01-01'
  AND  p.played_at <  '2026-01-01'
GROUP  BY s.song_id, s.title
ORDER  BY play_count DESC, s.song_id ASC
LIMIT  20;