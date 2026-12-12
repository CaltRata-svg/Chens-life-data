#!/bin/bash
set -u
mkdir -p data; cd data
# the /api/map endpoint refuses >50000 nodes, so use interpreter queries without buildings
COLS=(6.25 6.2825 6.315 6.3475 6.38); ROWS=(46.10 46.118 46.136 46.154 46.172)
MIR=("https://overpass-api.de" "https://overpass.kumi.systems" "https://overpass.private.coffee")
for r in 0 1 2 3; do for c in 0 1 2 3; do
  # only the previously missing areas: lower-left tile (r<2,c<2 in old 2x2 terms => rows 0-1, cols 0-1 of this 4x4... except 00_10) and upper-right
  need=0
  [ $r = 0 ] && [ $c = 1 ] && need=1
  [ $r = 2 ] && [ $c = 2 ] && need=1
  [ $r = 2 ] && [ $c = 3 ] && need=1
  [ $r = 3 ] && [ $c = 2 ] && need=1
  [ $need = 0 ] && continue
  bb="${ROWS[$r]},${COLS[$c]},${ROWS[$((r+1))]},${COLS[$((c+1))]}"
  q="[out:xml][timeout:120];(way[highway]($bb);way[landuse]($bb);way[natural]($bb);way[waterway]($bb);way[leisure]($bb);way[amenity=parking]($bb);rel[landuse]($bb);rel[natural]($bb);rel[leisure]($bb);node[natural=tree]($bb);node[highway=traffic_signals]($bb);node[highway=crossing]($bb););(._;>;);out;"
  f="osm_${r}${c}.xml"; ok=0
  for round in 1 2 3; do for m in "${MIR[@]}"; do
    curl -sS -m 200 --data-urlencode "data=$q" -o "$f" "$m/api/interpreter" && head -c 400 "$f" | grep -q "<osm" && ok=1 && break
    sleep 15
  done; [ $ok = 1 ] && break; done
  echo "$f ok=$ok $(stat -c %s "$f") $(head -c 200 "$f" | tr '\n' ' ' | cut -c1-120)"
  [ $ok = 1 ] && xz -T0 -6 -f "$f" || rm -f "$f"
  sleep 5
done; done
ls -l .
