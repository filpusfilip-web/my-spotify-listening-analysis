/*
Question 3: When did I first and last listen to each top 10 artist, and how many days have passed since the last time?

LOGIC
1. Find the top 10 artists by total hours played.
2. Get the first and last listening date per artist, counting only streams of at least 30 seconds.
3. Count the days from the last listen to the last date in the data.

NOTES
- The 30-second condition is inside MIN and MAX, so it does not affect the hours used for the ranking.
- The last date in the data is used instead of today's date, so the result stays the same every time the query is run.
- The data starts in late December 2015, so first listens from that time may not be the true first listen.
*/
WITH top10_artist AS(
  SELECT --From 01 query
    artist_name,
    SUM(ms_played/3600000.0) AS hours,
    MIN(IF(ms_played >= 30000, CAST(ts AS DATE),NULL)) AS first_listen,
    MAX(IF(ms_played >= 30000,CAST(ts AS DATE),NULL)) AS recent_listen
  FROM my_listening.streams_clean 
  GROUP BY artist_name
  ORDER BY hours DESC
  LIMIT 10
)
SELECT 
artist_name,
first_listen,
recent_listen,
DATE_DIFF((SELECT MAX(CAST(ts AS DATE)) FROM my_listening.streams_clean WHERE ms_played >= 30000), 
  recent_listen, DAY) AS days_since_last
FROM top10_artist
ORDER BY hours DESC;
