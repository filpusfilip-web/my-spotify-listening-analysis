/*
Question 1b: What share of my total listening time do my top 10 artists make up together?

LOGIC
1. Reuse the query from 1a as a CTE, with the percentages left unrounded.
2. Sum the percentages and round only the final result.
*/

WITH pct_calculation AS(
SELECT
artist_name,
COUNT(*) AS streams,
SUM(ms_played) / (SELECT SUM(ms_played) FROM my_listening.streams_clean)*100.0 AS stream_pct,
ROUND(SUM(ms_played/3600000.0),2) AS hours
FROM my_listening.streams_clean
GROUP BY artist_name
ORDER BY hours DESC
LIMIT 10)


SELECT
ROUND(SUM(stream_pct),2) AS pct_of_total
FROM pct_calculation;