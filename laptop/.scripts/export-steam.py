import json
import urllib.request
import urllib.parse
from getpass import getpass
from pathlib import Path

api_key = getpass("Steam API key: ").strip()
steam_id = input("SteamID64: ").strip()

params = urllib.parse.urlencode({
    "key": api_key,
    "steamid": steam_id,
    "include_appinfo": 1,
    "include_played_free_games": 1,
    "format": "json"
})

url = (
    "https://api.steampowered.com/"
    "IPlayerService/GetOwnedGames/v1/?" + params
)

with urllib.request.urlopen(url, timeout=60) as response:
    data = json.load(response)

if "games" not in data.get("response", {}):
    raise SystemExit(
        "No games returned. Check Steam privacy settings."
    )

games = data["response"]["games"]
games.sort(key=lambda g: g.get("name", "").casefold())

output = Path("steam-library.json")
output.write_text(
    json.dumps(games, indent=2, ensure_ascii=False),
    encoding="utf-8"
)

print(f"Exported {len(games)} games.")
print(f"Saved to: {output.resolve()}")
