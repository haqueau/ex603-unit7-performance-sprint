# Schema decision: Adding Region

I chose to normalize: a `regions` table with the code, display name and parent
region, and a `region_id` column on `listeners` instead of on `plays`. Plays is
the table that grows with every song played, already 3 million rows, so putting
region there would make every single insert bigger, while listeners has only
50,000 rows and a listener's region rarely changes. It also keeps indexes small:
an index with region on plays would cover 3 million rows, like the 91 to 116 MB
indexes I built in this sprint, and renaming a region or adding a sub-region
would mean updating millions of plays instead of one row in `regions`. The
trade-off is an extra join to listeners and regions when the report runs, but
both tables are small, and in Report B joining all 50,000 accounts only took a
few milliseconds. Report A showed me that a query is fast when the index starts
with the column being filtered, so the region filter turns into a list of
listeners, and each listener's plays come straight from
`idx_plays_user_played_track`. If big regions turn out to be too slow, I would
switch to the hybrid and copy `region_code` onto plays, while still keeping the
display names in `regions`.