/*
Question 7: Which artists did I listen to a lot but then stop playing?

LOGIC
1. Sum the total hours and find the last listening date per artist.
2. Keep artists with at least 10 hours in total and no stream of 30 seconds or more during 2026.

NOTES
- A 20-hour limit returned only 1 artist, so it was lowered to 10 hours (8 artists).
- 2026 covers data up to December 20.
*/

SELECT --From 03 query
  artist_name,
  ROUND(SUM(ms_played/3600000.0),1) AS hours,
  MAX(IF(ms_played >= 30000,CAST(ts AS DATE),NULL)) AS recent_listen
FROM my_listening.streams_clean 
GROUP BY artist_name
HAVING SUM(ms_played/3600000.0) >= 10 AND EXTRACT(YEAR FROM recent_listen) < 2026 
ORDER BY hours DESC;