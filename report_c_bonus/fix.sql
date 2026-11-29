-- Report C fix: no new index needed. idx_plays_user_played_track (user_id,
-- played_at, track_id) from Report A already holds every column this query
-- uses from plays, in the right order: jump to user_id = 1, read played_at
-- backwards (newest first), stop after 50 rows.
EXPLAIN (ANALYZE, BUFFERS)
SELECT p.played_at, s.title
FROM   plays p
JOIN   songs s ON s.song_id = p.track_id
WHERE  p.user_id = 1
ORDER  BY p.played_at DESC
LIMIT  50;