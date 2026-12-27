/*
Question 5: Which artists outside my top 10 have I played more unique tracks by than at least one top 10 artist?

LOGIC
1. Find the top 10 artists by total hours played.
2. Count the unique tracks per artist.
3. Use the lowest count among the top 10 artists as the threshold (MIN).
4. Keep the artists outside the top 10 above the threshold and show the first 10.

NOTES
- Only streams of at least 30 seconds count as played. The top 10 ranking uses all streams.
- 16 artists are above the threshold. 1 have more unique tracks than every top 10 artist (MAX instead of MIN).
*/
WITH top10_artist AS(
  SELECT --From 01 query
    artist_name, 
    SUM(ms_played/3600000.0) AS hours
  FROM my_listening.streams_clean 
  GROUP BY artist_name
  ORDER BY hours DESC
  LIMIT 10
),
num_songs AS(
    SELECT
    artist_name,
    COUNT(DISTINCT track_name) AS unique_tracks
  FROM my_listening.streams_clean
  WHERE ms_played >= 30000
  GROUP BY artist_name
)

SELECT 
artist_name, unique_tracks, 
FROM num_songs AS n
WHERE NOT EXISTS(SELECT artist_name FROM top10_artist AS t WHERE n.artist_name = t.artist_name)
  AND unique_tracks > (SELECT MIN(unique_tracks) FROM num_songs 
  WHERE artist_name IN (SELECT artist_name FROM top10_artist)) --MIN = 16 artists, MAX = 1 artist
ORDER BY unique_tracks DESC
LIMIT 10;
