-- Report C "before": what the plan looks like WITHOUT idx_plays_user_played_track.
-- DROP INDEX inside a transaction is undone by ROLLBACK, so the index comes back.
BEGIN;
DROP INDEX idx_plays_user_played_track;

EXPLAIN (ANALYZE, BUFFERS)
SELECT p.played_at, s.title
FROM   plays p
JOIN   songs s ON s.song_id = p.track_id
WHERE  p.user_id = 1
ORDER  BY p.played_at DESC
LIMIT  50;

ROLLBACK;