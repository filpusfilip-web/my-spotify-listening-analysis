/*
Question 1a: Who are my top 10 artists, how many hours have I listened to each, and what share of my total listening time does each one make up?

LOGIC
1. Count the streams and sum the playing time per artist, converted to hours
   (ms_played / 3,600,000).
2. Divide each artist's playing time by the total for all artists (subquery).
3. Sort by hours and keep the top 10.

NOTES
- Ranked by hours instead of streams, since 57% of all streams are shorter than 30 seconds.
*/

SELECT
artist_name,
COUNT(*) AS streams,
ROUND(SUM(ms_played/3600000.0),2) AS hours,
ROUND(SUM(ms_played) / (SELECT SUM(ms_played) FROM my_listening.streams_clean)*100.0,2) AS stream_pct
FROM my_listening.streams_clean
GROUP BY artist_name
ORDER BY hours DESC
LIMIT 10;