/*
Data cleaning: Create the view used by all questions.

LOGIC
1. Remove rows without a track name (3,129 rows, most likely podcasts).
2. Number the copies of each stream. Rows with the same track, timestamp and playing time are duplicates.
3. Keep only the first copy of each stream.

NOTES
- 561,021 rows before cleaning, 556,987 rows after.
*/

CREATE OR REPLACE VIEW my_listening.streams_clean AS
SELECT *
FROM my_listening.streams_raw
WHERE track_name IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY track_uri, ts, ms_played
  ORDER BY ts
) = 1;