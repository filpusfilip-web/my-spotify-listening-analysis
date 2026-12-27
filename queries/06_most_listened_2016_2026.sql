/*
Question 6: Which artist did I listen to the most each year from 2016 to 2026?

LOGIC
1. Sum the hours per artist and year.
2. Rank the artists within each year and keep number one.

NOTES
- 2015 is excluded (only one week of data). 2026 covers data up to December 20.
*/
WITH all_hours AS(
SELECT 
EXTRACT(YEAR FROM ts) AS year,
 artist_name,
SUM(ms_played/3600000.0) AS hours,
FROM my_listening.streams_clean
WHERE EXTRACT(YEAR FROM ts) != 2015 
GROUP BY artist_name, year
)

SELECT
artist_name, year,
ROUND(hours,1) AS hours
FROM
(SELECT 
artist_name, year, hours,
RANK()OVER(PARTITION BY year ORDER BY hours DESC) AS rnk
FROM all_hours)
WHERE rnk = 1
ORDER BY year DESC;