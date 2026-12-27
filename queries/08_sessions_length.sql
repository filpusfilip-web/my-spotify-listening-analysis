/*
Question 8: How long are my listening sessions, and how has their length changed over the years?

LOGIC
1. Calculate when each stream started (ts is when it ended): ts - ms_played.
2. Start a new session when the pause since the previous stream is longer
   than 10 minutes.
3. Number the sessions with a running total and sum the time played in each.
4. Count the sessions and calculate median and average length per year.

NOTES
- Pauses are not included in the session length.
- The median is the main measure, since a few very long sessions raise the average.
- A session that crosses New Year is counted once in each year.
- 2015 is excluded (only one week of data). 2026 covers data up to December 20.
*/

WITH flags AS(
SELECT 
ts, track_name, ms_played,
CASE WHEN TIMESTAMP_DIFF(start_ts, prev_ts, SECOND) > 600 THEN 1 ELSE 0 END AS new_session
FROM
  (SELECT 
  ts, track_name, ms_played,
  TIMESTAMP_SUB(ts, INTERVAL ms_played MILLISECOND) AS start_ts,
  LAG(ts,1)OVER(ORDER BY ts ASC) AS prev_ts
  FROM my_listening.streams_clean)),
  
sessions AS(
  SELECT 
  EXTRACT(YEAR FROM ts) AS year,
  ms_played, 
  SUM(new_session)OVER(ORDER BY ts ASC) AS session_id
  FROM flags
),

 session_length AS(
SELECT 
year,
session_id,
SUM(ms_played/60000.0) AS session_length_minutes
FROM sessions
GROUP BY year,session_id
 )
 SELECT 
 year,
 COUNT(session_id) AS sessions_per_year,
 APPROX_QUANTILES(ROUND(session_length_minutes,1), 2)[OFFSET(1)] AS median_session,
 ROUND(AVG(session_length_minutes),1) AS avg_per_year
 FROM session_length
 WHERE year > 2015
 GROUP BY year
 ORDER BY year ASC;