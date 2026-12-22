# my-spotify-listening-analysis
Analysis of my spotify listening history.


## Data

My personal [Spotify Extended Streaming History](https://www.spotify.com/account/privacy/), requested from Spotify: 561,021 streams starting in 2015. Each row is one stream.

The 43 original JSON files were merged into one newline-delimited JSON file with Python and loaded into BigQuery as `my_listening.streams_raw`. IP address and country were removed before upload. The raw data is not published for privacy reasons.

| Column | Type | Description |
|---|---|---|
| `ts` | TIMESTAMP | When the stream ended (UTC) |
| `ms_played` | INTEGER | How long the track was played, in milliseconds |
| `track_name` | STRING | Track name |
| `artist_name` | STRING | Album artist |
| `album_name` | STRING | Album name |
| `track_uri` | STRING | Unique Spotify ID for the track |
| `platform` | STRING | Device or platform used |
| `reason_start` | STRING | Why the stream started |
| `reason_end` | STRING | Why the stream ended |
| `shuffle` | BOOLEAN | Whether shuffle was on |
| `skipped` | BOOLEAN | Whether the track was skipped |
