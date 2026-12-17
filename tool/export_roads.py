#!/usr/bin/env python3
"""Ekspor jalan OSM Kab. Sambas ke assets/data/roads.json (snap Street View).

Jalankan manual saat data OSM berubah: python3 tool/export_roads.py
Format: [[lng,lat,lng,lat,...], ...] (satu array per ruas jalan, 5 desimal,
disederhanakan ~2 m). Data (c) OpenStreetMap contributors, ODbL.
"""
import json, math, time, urllib.parse, urllib.request

BBOX = "0.96,108.90,2.09,109.76"  # S,W,N,E - mencakup Kab. Sambas
QUERY = f"""[out:json][timeout:180];
way["highway"~"^(motorway|trunk|primary|secondary|tertiary|unclassified|residential|living_street|service|track|pedestrian|motorway_link|trunk_link|primary_link|secondary_link|tertiary_link)$"]({BBOX});
out geom tags;"""
EPS = 2e-5  # derajat (~2 m)


def simplify(pts, eps):
    if len(pts) < 3:
        return pts
    (x1, y1), (x2, y2) = pts[0], pts[-1]
    dx, dy = x2 - x1, y2 - y1
    n = math.hypot(dx, dy)
    best, idx = 0.0, 0
    for i in range(1, len(pts) - 1):
        x, y = pts[i]
        d = math.hypot(x - x1, y - y1) if n == 0 else abs(dy * x - dx * y + x2 * y1 - y2 * x1) / n
        if d > best:
            best, idx = d, i
    if best > eps:
        return simplify(pts[: idx + 1], eps)[:-1] + simplify(pts[idx:], eps)
    return [pts[0], pts[-1]]


MIRRORS = [
    "https://overpass-api.de/api/interpreter",
    "https://overpass.kumi.systems/api/interpreter",
    "https://overpass.private.coffee/api/interpreter",
    "https://maps.mail.ru/osm/tools/overpass/api/interpreter",
]


def fetch():
    """Coba tiap mirror Overpass (2x) sampai satu berhasil."""
    body = urllib.parse.urlencode({"data": QUERY}).encode()
    for url in MIRRORS:
        for attempt in range(2):
            try:
                req = urllib.request.Request(
                    url, data=body, headers={"User-Agent": "sambasku-roads/1.0"}
                )
                return json.load(urllib.request.urlopen(req, timeout=200))["elements"]
            except Exception as e:  # 502/429/timeout: lanjut mirror berikutnya
                print(f"{url} gagal ({attempt + 1}/2): {e}")
                time.sleep(3)
    raise SystemExit("semua mirror Overpass gagal")


ways = fetch()
out = []
for w in ways:
    g = w.get("geometry")
    if not g or len(g) < 2:
        continue
    pts = simplify([(round(p["lon"], 5), round(p["lat"], 5)) for p in g], EPS)
    out.append([c for p in pts for c in p])
with open("assets/data/roads.json", "w") as f:
    json.dump(out, f, separators=(",", ":"))
print(f"{len(out)} ruas ditulis")
