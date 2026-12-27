"""
Converts Spotify's extended streaming history (JSON) to one newline-delimited
JSON file that can be loaded into BigQuery.

Only the columns needed for the analysis are kept. IP address and country
are left out for privacy reasons.

Usage: place this script in the same folder as the Streaming_History_Audio_*.json
files and run: python convert.py
"""

import json
from pathlib import Path

KEEP = {
    "ts": "ts",
    "ms_played": "ms_played",
    "master_metadata_track_name": "track_name",
    "master_metadata_album_artist_name": "artist_name",
    "master_metadata_album_album_name": "album_name",
    "spotify_track_uri": "track_uri",
    "platform": "platform",
    "reason_start": "reason_start",
    "reason_end": "reason_end",
    "shuffle": "shuffle",
    "skipped": "skipped",
}

folder = Path(__file__).parent
paths = sorted(folder.glob("Streaming_History_Audio_*.json"))
print(len(paths), "files found")

n = 0
with open(folder / "streams.jsonl", "w", encoding="utf-8") as out:
    for path in paths:
        for row in json.loads(path.read_text(encoding="utf-8")):
            clean = {new: row.get(old) for old, new in KEEP.items()}
            out.write(json.dumps(clean, ensure_ascii=False) + "\n")
            n += 1
print(n, "rows")