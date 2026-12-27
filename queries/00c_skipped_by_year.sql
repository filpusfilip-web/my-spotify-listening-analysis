SELECT
  EXTRACT(YEAR FROM ts) AS year,
  COUNT(*) AS streams,
  ROUND(COUNTIF(skipped = TRUE) / COUNT(*) * 100, 2) AS pct_skipped,
  ROUND(COUNTIF(ms_played < 30000) / COUNT(*) * 100, 2) AS pct_under_30s
FROM my_listening.streams_clean
GROUP BY year
ORDER BY year DESC;