SELECT
ROUND(CAST(SUM(ms_played/3600000) AS DECIMAL), 2) AS total_hours_played,
MAX(ts) AS most_recent_stream,
MIN(ts) AS first_stream,
COUNT(DISTINCT artist_name) AS unique_artists,
COUNT(DISTINCT CONCAT(artist_name, ' - ', track_name)) AS unique_tracks
FROM my_listening.streams_clean
WHERE track_name IS NOT NULL;