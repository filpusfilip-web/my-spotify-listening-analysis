/*
Question 4: Which songs by artists outside my top 10 have more listening time than the weakest top track in the top 10?

LOGIC
1. Find the top 10 artists by total hours played.
2. Sum the hours per song for all other artists (NOT EXISTS).
3. Find each top 10 artist's most played song and use the lowest value
   as the threshold.
4. Keep the songs above the threshold and show the 10 most played.

NOTES
- 55 songs are above the threshold.
*/

WITH top10_artist AS(
  SELECT --From 01 query
    artist_name,
    SUM(ms_played/3600000.0) AS hours,
  FROM my_listening.streams_clean 
  GROUP BY artist_name
  ORDER BY hours DESC
  LIMIT 10
),
song_outside_top10 AS(
  SELECT
    track_name, artist_name,
    SUM(ms_played/3600000.0) AS hours
  FROM my_listening.streams_clean AS s
  WHERE NOT EXISTS (SELECT artist_name FROM top10_artist AS t
  WHERE t.artist_name = s.artist_name)
  GROUP BY track_name, artist_name
),
threshold AS(
  SELECT
    track_name, artist_name,
    SUM(ms_played/3600000.0) AS hours,
    RANK()OVER(PARTITION BY artist_name ORDER BY SUM(ms_played/3600000.0) DESC) AS threshold_rnk
  FROM my_listening.streams_clean AS s
  WHERE EXISTS (SELECT artist_name FROM top10_artist AS t
  WHERE t.artist_name = s.artist_name)
  GROUP BY track_name, artist_name
)
SELECT 
track_name, artist_name, ROUND(hours,1) AS hours
FROM song_outside_top10 AS outside
WHERE (SELECT MIN(hours) FROM threshold WHERE threshold_rnk = 1) < outside.hours
ORDER BY outside.hours DESC
LIMIT 10; --55 songs above threshold