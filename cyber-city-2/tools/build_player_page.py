"""Builds docs/player/index.html (the player field guide) from the repo itself: district names,
colours and bosses from src/shared/Layout.luau, and each challenge's title, course week and
objective from src/server/Levels. Never answers. Run: python tools/build_player_page.py"""
import json
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent
layout = (ROOT / "src/shared/Layout.luau").read_text(encoding="utf-8")

districts = []
for m in re.finditer(
    r'\{ key = "(\w+)", name = "([^"]+)", theme = "([^"]+)", color = Color3.fromRGB\((\d+), (\d+), (\d+)\),\s*'
    r'cx = (-?\d+), cz = (-?\d+), ew = "([^"]+)", ns = "[^"]+", nsRoad = \d+, first = (\d+), boss = "([^"]+)", order = (\d+)',
    layout,
):
    key, name, theme, r, g, b, cx, cz, street, first, boss, order = m.groups()
    districts.append(dict(key=key, name=name, theme=theme, color="#%02x%02x%02x" % (int(r), int(g), int(b)),
                          cx=int(cx), cz=int(cz), street=street, first=int(first), boss=boss, order=int(order)))
assert len(districts) == 8, len(districts)

weeks = re.findall(r'"([^"]+)"', re.search(r"Layout.Weeks = \{(.*?)\}", layout, re.S).group(1))

levels = {}
for f in sorted((ROOT / "src/server/Levels").glob("*.luau")):
    if f.stem == "HQ":  # the hand-in desk, not a challenge
        continue
    s = f.read_text(encoding="utf-8")
    lid = re.search(r'id = "(\w+)"', s).group(1)
    levels[lid] = dict(
        title=re.search(r'title = "([^"]+)"', s).group(1),
        week=int(re.search(r"week = (\d+)", s).group(1)),
        objective=re.search(r'objective = "([^"]+)"', s).group(1),
    )
assert len(levels) == 49, len(levels)

data = json.dumps(dict(districts=districts, levels=levels, weeks=weeks), ensure_ascii=False).replace("</", "<\\/")
template = (ROOT / "docs/player/template.html").read_text(encoding="utf-8")
out = template.replace("__DATA__", data)
(ROOT / "docs/player/index.html").write_text(out, encoding="utf-8", newline="\n")
print("wrote docs/player/index.html:", len(levels), "challenges,", len(out), "bytes")
