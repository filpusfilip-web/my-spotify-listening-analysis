/*
Question 2: What is my most played track by each of my top 10 artists, measured in listening time, and what share of that artist's total does it account for?

LOGIC
1. Find the top 10 artists by total hours played.
2. Sum the hours per track for those artists.
3. Rank the tracks within each artist and keep number one.
4. Divide the track's hours by the artist's total hours to get the share.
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
top_songs AS(
  SELECT
    artist_name,
    track_name,
    SUM(ms_played/3600000.0) AS track_hours        
  FROM my_listening.streams_clean 
  WHERE artist_name IN (SELECT artist_name FROM top10_artist)
  GROUP BY artist_name, track_name           
),
ranked AS(
  SELECT
  artist_name,
  track_name,
  track_hours,
  RANK()OVER(PARTITION BY artist_name ORDER BY track_hours DESC) AS rnk
  FROM top_songs
) 


SELECT
r.artist_name,
r.track_name,
ROUND(r.track_hours,1) AS track_hours,
ROUND(r.track_hours * 100.0/(SELECT hours 
  FROM top10_artist AS t WHERE t.artist_name = r.artist_name ),1) AS pct_of_artist
FROM ranked AS r
WHERE rnk = 1
ORDER BY track_hours DESC;