# my-spotify-listening-analysis
Analysis of my spotify listening history.

## Key Findings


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

## Data Quality

**Cleaning**
- **Missing values:** 3,129 of 561,021 rows (0.56%) have no track, artist, album or URI. They account for 7.9% of the total listening time and average about 20 minutes each, which strongly suggests podcasts or audiobooks. These rows are excluded from the analysis.
- **Duplicates:** 905 surplus rows (0.16%) had the same timestamp, track and playing time as another row. One copy of each was kept. After cleaning, 556,987 streams remain.

**The cleaned data**
- **Time period:** from December 2015 to December 20, 2026. 2015 only covers one week, so it is not comparable with other years.
- **Total music listening time:** 12,271 hours, or about 511 full days.
- **Variety:** 46,635 unique tracks by 17,354 unique artists. A track is counted as a unique combination of artist and track name, since the same song can have several Spotify IDs.
- **Short streams:** 57.2% of streams are shorter than 30 seconds, but they account for only 2.4% of the listening time. Artists and tracks are therefore ranked by hours played, not by number of streams.
- **Skips:** The `skipped` column is not reliable before 2023. It shows 0% skips for 2017–2021, even though 39–70% of streams in those years were shorter than 30 seconds. Streams under 30 seconds are therefore used to compare skipping behaviour over time.

All questions use the cleaned view `streams_clean`. Any additional filters are stated under each question.


## Questions

"Top 10 artists" always means the ten artists I have listened to for the most hours.

### My top 10 artists

1. Who are my top 10 artists, how many hours have I listened to each, and what share of my total listening time do they make up?
2. What is my most played track by each top 10 artist, measured in listening time, and what share of that artist's total does it account for?
3. When did I first and last listen to each top 10 artist, and how many days have passed since the last time?

### Beyond the top 10

4. Which tracks by other artists have more listening time than the top track of at least one top 10 artist?
5. Which artists outside the top 10 have I played more unique tracks by than at least one top 10 artist?

### Changes over time

6. Which artist did I listen to the most each year from 2016 to 2026?
7. Which artists did I listen to a lot but then stop playing?
8. How long are my listening sessions, and how has their length changed over the years?

## Results and Analysis

### Question 1. Who are my top 10 artists?

| Artist | Hours | Share of total |
|---|---|---|
| ... | ... | ... |

**Result:** One sentence that answers the question.

**Analysis:** What does it mean, and why might it look this way?

[View query](queries/01_top_artists.sql)
## Limitations



