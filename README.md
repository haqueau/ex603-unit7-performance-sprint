# EX 603 · Unit 7 Performance Sprint

**Name:** Auyon Haque

**Teammates:** None. I could not attend the live session and completed the sprint on my own.

Database: `ex603_data`, music streaming schema from Unit 4 plus `load_data_unit7_scaleup.sql` (3,000,226 plays).
Each plan was captured with `psql -e -f <file> > <plan>.txt`, so every plan file starts with the exact SQL that produced it.

| Report | Problem in the before plan | Fix | Before | After |
|---|---|---|---|---|
| A: Top songs this year | Seq Scan on all 3M plays; no index starts with `user_id` | Composite index `(user_id, played_at, track_id)` | 71 ms, ~22,000 pages | 1.4 ms, 57 pages |
| B: Top listeners this month | `DATE(played_at)` hides the column from the index; Seq Scan, estimate 6,250 vs ~123,000 actual | Range on `played_at`, plus a covering index replacing `idx_plays_played_at` | 104 ms, ~23,500 pages | 32 ms, ~1,000 pages |
| C (bonus): Recent listening | Walked the date index and discarded 7,233 other listeners' rows | No new index; Report A's index already covers it | 29 ms, ~7,350 pages | 0.33 ms, 44 pages |

Report C's before plan drops `idx_plays_user_played_track` inside a transaction and rolls it back, to show the plan without that index; the index was never removed.

- `indexes.sql`: every index kept, with reasoning
- `schema_recommendation.md`: the "Adding Region" decision