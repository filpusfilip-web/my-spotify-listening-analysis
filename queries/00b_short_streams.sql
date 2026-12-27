SELECT
  COUNTIF(ms_played < 30000) AS short_streams,
  ROUND(COUNTIF(ms_played < 30000)/ COUNT(*) * 100, 2) AS pct_of_streams,
  ROUND(SUM(IF(ms_played < 30000, ms_played, 0)) / SUM(ms_played) * 100, 2) AS pct_of_time
FROM my_listening.streams_clean;