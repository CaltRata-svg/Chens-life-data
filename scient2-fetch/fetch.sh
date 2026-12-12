#!/bin/bash
set -u
mkdir -p data; cd data
# tiles that failed: (r,c) = (0,0) and (1,1); split into quarters for lighter requests
COLS=(6.25 6.315 6.38); ROWS=(46.10 46.136 46.172)
MIR=("https://overpass.private.coffee" "https://overpass.kumi.systems" "https://overpass-api.de")
for rc in "0 0" "1 1"; do set -- $rc; r=$1; c=$2
  for hx in 0 1; do for hy in 0 1; do
    x0=$(python3 -c "print(${COLS[$c]}+$hx*(${COLS[$((c+1))]}-${COLS[$c]})/2)"); x1=$(python3 -c "print(${COLS[$c]}+($hx+1)*(${COLS[$((c+1))]}-${COLS[$c]})/2)")
    y0=$(python3 -c "print(${ROWS[$r]}+$hy*(${ROWS[$((r+1))]}-${ROWS[$r]})/2)"); y1=$(python3 -c "print(${ROWS[$r]}+($hy+1)*(${ROWS[$((r+1))]}-${ROWS[$r]})/2)")
    f="osm_${r}${c}_${hx}${hy}.xml"; ok=0
    for round in 1 2 3 4; do for m in "${MIR[@]}"; do
      curl -sS -m 300 -o "$f" "$m/api/map?bbox=$x0,$y0,$x1,$y1" && head -c 300 "$f" | grep -q "<osm" && ok=1 && break
      sleep 25
    done; [ $ok = 1 ] && break; done
    echo "$f ok=$ok $(stat -c %s "$f")"
    [ $ok = 1 ] && xz -T0 -6 -f "$f" || rm -f "$f"
    sleep 8
  done; done
done
ls -l .
