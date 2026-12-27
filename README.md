# my-spotify-listening-analysis
Analysis of my spotify listening history.

## Key Findings

## Method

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

4. Which songs by artists outside my top 10 have more listening time than the weakest top track in the top 10?
5. Which artists outside the top 10 have I played more unique tracks by than at least one top 10 artist?

### Changes over time

6. Which artist did I listen to the most each year from 2016 to 2026?
7. Which artists did I listen to a lot but then stop playing?
8. How long are my listening sessions, and how has their length changed over the years?

## Results and Analysis

### Question 1. Who are my top 10 artists, and what share of my total listening time do they make up?

| Artist | Streams | Hours | Share of total |
|---|---|---|---|
| Post Malone | 20,916 | 601.1 | 4.90% |
| Khalid | 11,761 | 363.0 | 2.96% |
| Avicii | 9,724 | 245.7 | 2.00% |
| Drake | 5,308 | 143.7 | 1.17% |
| Two Door Cinema Club | 3,045 | 125.7 | 1.02% |
| Kygo | 5,081 | 124.8 | 1.02% |
| The Weeknd | 4,669 | 121.4 | 0.99% |
| Empire Of The Sun | 3,010 | 111.2 | 0.91% |
| Calvin Harris | 4,733 | 110.0 | 0.90% |
| Queen | 4,148 | 102.0 | 0.83% |

**Together, the top 10 make up 16.7% of my total listening time.**

**Analysis:** Ten of 17,354 artists account for about one sixth of my listening time. Post Malone stands out with 601 hours, 66% more than Khalid in second place. Ranking by hours instead of streams matters: Two Door Cinema Club is fifth by hours but only ninth of these ten by number of streams, because I listen longer each time (about 2.5 minutes per stream, compared with 1.7 for Post Malone).

[View query](queries/01_top_artists.sql)


### Question 2. What is my most played track by each top 10 artist, and what share of that artist's total does it account for?

| Artist | Track | Hours | Share of artist |
|---|---|---|---|
| Post Malone | Stay | 42.1 | 7.0% |
| Drake | Passionfruit | 37.7 | 26.2% |
| Two Door Cinema Club | Undercover Martyn | 33.0 | 26.3% |
| Khalid | Better | 30.2 | 8.3% |
| Avicii | All You Need Is Love | 25.6 | 10.4% |
| Empire Of The Sun | Friends | 19.9 | 17.9% |
| Calvin Harris | Pray to God (feat. HAIM) | 14.2 | 12.9% |
| Queen | Somebody To Love - Remastered 2011 | 13.7 | 13.4% |
| The Weeknd | Rockin' | 12.9 | 10.7% |
| Kygo | Stay (feat. Maty Noyes) | 12.5 | 10.0% |

**Result:** 

**Analysis:** My most played track, "Stay" by Post Malone, makes up only 7% of my time with the artist, which is supported by the results in 01 I listen broadly across the catalogue. Drake and Two Door Cinema Club show the opposite pattern: a single track accounts for more than a quarter of my listening. Different versions of a song, such as remasters, are counted as separate tracks.


## Limitations

## How to reproduce




