-- Indexes kept on plays (plays_pkey on play_id comes from the primary key).

-- Reports A and C: user_id equality first, then played_at, plus track_id so both are Index Only Scans.
CREATE INDEX IF NOT EXISTS idx_plays_user_played_track
    ON plays (user_id, played_at, track_id);

-- Report B: replaces idx_plays_played_at; INCLUDE columns let the month scan skip the table.
CREATE INDEX IF NOT EXISTS idx_plays_played_at_cover
    ON plays (played_at) INCLUDE (user_id, play_duration_seconds);
DROP INDEX IF EXISTS idx_plays_played_at;