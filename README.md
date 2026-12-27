# 11 Years of My Spotify Listening

An SQL analysis of my own Spotify history from December 2015 to December 2026: 556,987 streams and 12,271 hours of music. I explore my favorite artists, how my listening has changed over the years, and how long I listen at a time. Built in Google BigQuery.

## Key Findings

- **I stay loyal to my favorite artists.** All of my top 10 artists first appear before 2019, and nine of them were still played in the last week of the data. Post Malone was my most played artist seven years in a row.
- **My sessions are similar from year to year.** Since 2018 the median session has been 16–26 minutes. The exception is 2020, when it dropped to 4.7 minutes, probably because I used YouTube more for music.
- **I skip a lot, but it takes almost no time.** 57% of my streams are shorter than 30 seconds, but they make up only 2.4% of my listening time. I often look for a specific artist or mood, so a skip usually means "not right now" rather than "I don't like this song".

## Method
- **Listening time over streams:** Artists and tracks are ranked by hours played, since 57% of all streams are shorter than 30 seconds but make up only 2.4% of the listening time.
- **30-second limit:** Questions 3, 5 and 7 only count streams of at least 30 seconds as an actual listen, so that quick skips are ignored.
- **Sessions:** A new session starts after a pause of more than 10 minutes. The median is the main measure, since a few very long sessions raise the average.
- **SQL techniques:** CTEs, window functions, correlated subqueries, EXISTS / NOT EXISTS, conditional aggregation and sessionization.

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

View query: [create `streams_clean`](queries/00d_streams_clean.sql)

**The cleaned data**
- **Time period:** from December 2015 to December 20, 2026. 2015 only covers one week, so it is not comparable with other years.
- **Total music listening time:** 12,271 hours, or about 511 full days.
- **Variety:** 46,635 unique tracks by 17,354 unique artists. A track is counted as a unique combination of artist and track name, since the same song can have several Spotify IDs.
- **Short streams:** 57.2% of streams are shorter than 30 seconds, but they account for only 2.4% of the listening time. Artists and tracks are therefore ranked by hours played, not by number of streams.
- **Skips:** The `skipped` column is not reliable before 2023. It shows 0% skips for 2017–2021, even though 39–70% of streams in those years were shorter than 30 seconds. Streams under 30 seconds are therefore used to compare skipping behaviour over time.

All questions use the cleaned view `streams_clean`. Any additional filters are stated under each question.

View queries: [overview](queries/00a_Overview.sql) · [short streams](queries/00b_short_streams.sql) · [skips by year](queries/00c_skipped_by_year.sql)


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

**Analysis:** Ten of 17,354 artists account for about one sixth of my listening time. Post Malone stands out with 601 hours, 66% more than Khalid in second place. Ranking by hours instead of streams matters: Two Door Cinema Club is fifth by hours but only ninth of these ten by number of streams, because I listen longer each time (about 2.5 minutes per stream, compared with 1.7 for Post Malone). The same applies to Empire Of The Sun, which has the fewest streams in the top 10 but ranks eighth by hours.

View queries: [top 10 artists](queries/01a_top_artists.sql) · [combined share](queries/01b_cumulative_share.sql)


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

**Analysis:** My most played track, "Stay" by Post Malone, makes up only 7% of my time with the artist, which suggests that I listen broadly across the catalogue. Khalid is similar at 8%. Drake and Two Door Cinema Club show the opposite pattern: a single track accounts for more than a quarter of my listening. Different versions of a song, such as remasters, are counted as separate tracks.

[View query](queries/02_top_tracks.sql)


### Question 3. When did I first and last listen to each top 10 artist, and how many days have passed since the last time?

| Artist | First listen | Last listen | Days since last listen |
|---|---|---|---|
| Post Malone | 2017-03-19 | 2026-12-19 | 1 |
| Khalid | 2017-04-14 | 2026-12-18 | 2 |
| Avicii | 2015-12-26 | 2026-12-20 | 0 |
| Drake | 2015-12-25 | 2026-12-20 | 0 |
| Two Door Cinema Club | 2017-01-03 | 2026-12-19 | 1 |
| Kygo | 2015-12-25 | 2026-12-13 | 7 |
| The Weeknd | 2015-12-26 | 2026-12-18 | 2 |
| Empire Of The Sun | 2018-11-23 | 2026-12-19 | 1 |
| Calvin Harris | 2016-01-06 | 2026-12-15 | 5 |
| Queen | 2016-01-13 | 2026-08-21 | 121 |

Only streams of at least 30 seconds count as a listen. Days are counted to the last date in the data, December 20, 2026.

**Analysis:** Nine of my top 10 artists were played within the last week of the data, so they are still relevant to my listening habits today. The exception is Queen, last played 121 days earlier. Six of the ten first appear in late 2015 or early 2016, when the data begins, and all of them before 2019. My top two, Post Malone and Khalid, first appear within a month of each other in 2017.

[View query](queries/03_first_last_listen.sql)


### Question 4. Which songs by artists outside my top 10 have more listening time than the weakest top track in the top 10?

| Track | Artist | Hours |
|---|---|---|
| Redbone | Childish Gambino | 36.5 |
| Just the Two of Us (feat. Bill Withers) | Grover Washington, Jr. | 30.9 |
| Overflow (feat. Helen Tess) | smle | 27.9 |
| 1-800-273-8255 | Logic | 26.2 |
| Moonlight Lady | Julio Iglesias | 24.8 |
| Taking A Walk | Trippie Redd | 23.2 |
| Tell Me | Take/Five | 22.9 |
| Glimpse of Us | Joji | 22.3 |
| What Once Was | Her's | 21.8 |
| Ocean Drive | Duke Dumont | 20.7 |

55 songs are above the threshold. The table shows the 10 most played.

**Analysis:** The weakest top track is "Stay" by Kygo at 12.5 hours, and 55 songs by other artists exceed it. "Redbone" by Childish Gambino (36.5 hours) would rank third among the top tracks in question 2, even though the artist is outside my top 10.

[View query](queries/04_songs_outside_top10.sql)


### Question 5. Which artists outside the top 10 have I played more unique tracks by than at least one top 10 artist?

| Artist | Unique tracks |
|---|---|
| Lofi Fruits Music | 263 |
| Michael Jackson | 74 |
| Hov1 | 66 |
| Calmly | 65 |
| David Guetta | 61 |
| Veronica Maggio | 57 |
| XXXTENTACION | 49 |
| Kanye West | 46 |
| Juice WRLD | 45 |
| Metallica | 41 |

Only streams of at least 30 seconds are counted. 16 artists are above the threshold. The table shows the 10 with the most unique tracks.

**Analysis:** Lofi Fruits Music is far ahead, with about 190 more unique tracks than Michael Jackson in second place. The main reason is that I used it as background music when I studied. I preferred music I did not recognize, since it helped me stay focused.

[View query](queries/05_most_diverse_stream_outside_top10.sql)


### Question 6. Which artist did I listen to the most each year from 2016 to 2026?

| Year | Artist | Hours |
|---|---|---|
| 2026 | Khalid | 33.2 |
| 2025 | Khalid | 49.3 |
| 2024 | Post Malone | 71.8 |
| 2023 | Post Malone | 120.3 |
| 2022 | Post Malone | 74.8 |
| 2021 | Post Malone | 41.0 |
| 2020 | Post Malone | 22.1 |
| 2019 | Post Malone | 90.8 |
| 2018 | Post Malone | 89.9 |
| 2017 | Michael Jackson | 23.5 |
| 2016 | The Chainsmokers | 7.9 |

2026 covers data up to December 20.

**Analysis:** Post Malone was my most played artist for seven years in a row (2018–2024), after I first listened to him in 2017. Khalid, my second most played artist overall, took over in 2025 and 2026. The hours for the top artist rose until 2019, dropped sharply in 2020, peaked at 120 hours in 2023 and have fallen every year since.

[View query](queries/06_most_listened_2016_2026.sql)


### Question 7. Which artists did I listen to a lot but then stop playing?

| Artist | Hours | Last listen |
|---|---|---|
| Lofi Fruits Music | 20.1 | 2025-12-14 |
| TheFatRat | 17.3 | 2024-10-02 |
| ZAYN | 14.1 | 2025-01-10 |
| Bronski Beat | 13.7 | 2025-12-10 |
| Blandade Känslor | 11.7 | 2021-07-10 |
| Dree Low | 10.6 | 2021-12-06 |
| Benoît Pioulard | 10.3 | 2025-05-26 |
| KC & The Sunshine Band | 10.2 | 2024-12-19 |

Artists with at least 10 hours in total and no stream of 30 seconds or more during 2026 (data up to December 20).

**Analysis:** None of my top 10 artists are on the list. "A lot" is relative: the limit is 10 hours, while Post Malone has over 600. Dree Low and Blandade Känslor stand out, since I last played them in 2021. As I remember it, Dree Low's music was removed from Spotify, so I may not have stopped by choice. Lofi Fruits Music, which has the most unique tracks in question 5, is also on the list. I used it to focus while studying but lost interest in it, and last played it in December 2025.

[View query](queries/07_artists_i_stopped_playing.sql)


### Question 8. How long are my listening sessions, and how has their length changed over the years?

![Bar chart of my median listening session in minutes per year: 2016 37.0, 2017 34.2, 2018 22.4, 2019 22.1, 2020 4.7, 2021 16.3, 2022 21.0, 2023 24.7, 2024 26.1, 2025 21.4, 2026 16.4 (data up to December 20).](images/08_median_session_length.png)

![Bar chart of my number of listening sessions per year: 2016 386, 2017 1,332, 2018 1,969, 2019 1,568, 2020 1,104, 2021 1,253, 2022 1,766, 2023 2,234, 2024 2,488, 2025 2,124, 2026 1,645 (data up to December 20).](images/08_sessions_per_year.png)

| Year | Sessions | Median length (min) | Average length (min) |
|---|---|---|---|
| 2016 | 386 | 37.0 | 54.7 |
| 2017 | 1,332 | 34.2 | 61.0 |
| 2018 | 1,969 | 22.4 | 45.3 |
| 2019 | 1,568 | 22.1 | 38.6 |
| 2020 | 1,104 | 4.7 | 24.0 |
| 2021 | 1,253 | 16.3 | 36.1 |
| 2022 | 1,766 | 21.0 | 39.4 |
| 2023 | 2,234 | 24.7 | 42.4 |
| 2024 | 2,488 | 26.1 | 42.7 |
| 2025 | 2,124 | 21.4 | 38.6 |
| 2026 | 1,645 | 16.4 | 36.1 |

A new session starts after a pause of more than 10 minutes. Pauses are not included in the length. 2026 covers data up to December 20.

**Analysis:** My sessions were longest in 2016 and 2017, with a median of 34–37 minutes. Since 2018 the median has stayed between 16 and 26 minutes, except in 2020, when it dropped to 4.7. There were also about 230 fewer sessions in 2020 than in 2017. As I remember it, I used YouTube more for music that year, which is probably the main reason. The average is longer than the median every year, which suggests that a few very long sessions raise it.

[View query](queries/08_sessions_length.sql)

## What This Could Mean for Spotify

- **Long-form music could help keep listeners.** In 2020 my median session dropped to 4.7 minutes. As I remember it, I had moved much of my listening to YouTube, for livestreams and long music mixes. If other users do the same, there could be business value in continuous formats such as long mixes, radio-style segments or live sets.
- **How to test it:** Find users whose listening time drops sharply without them cancelling, ask where they listen instead, and A/B test whether long-form formats bring them back.
- **A skip is not always a dislike.** I often skip because I am looking for a specific artist or mood. Several quick skips in a row could be a signal to suggest a different mood, rather than to downrank each song.

## Limitations
- The data comes from one person, so the results cannot be generalized to other Spotify users.
- 2015 only covers one week and 2026 ends on December 20, so these years are not fully comparable with the others.
- The data shows what was played, not why. Background listening counts the same as active listening.
- Different versions of a song, such as remasters, are counted as separate tracks.
- The 10-hour limit (question 7) and the 10-minute pause (question 8) are my own choices. Other limits would give different results.

## How to reproduce
1. Request your *Extended streaming history* from Spotify's privacy settings.
2. Place [`convert.py`](convert.py) in the same folder as the JSON files and run it. It creates `streams.jsonl`, with one stream per row and without IP address and country.
3. Load the file into BigQuery as `my_listening.streams_raw`.
4. Run [`00d_streams_clean.sql`](queries/00d_streams_clean.sql) to create the cleaned view.
5. Run the queries for questions 1–8.

The raw data is not included for privacy reasons.



