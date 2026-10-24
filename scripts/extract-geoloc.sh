#!/usr/bin/env bash
set -euo pipefail

# Usage: scripts/extract-geoloc.sh <folder> [output-dir]
# Writes <output-dir>/yyyymmdd-hhmmss-geoloc.md (output-dir defaults to .)
DIR="${1:?Usage: $0 <folder> [output-dir]}"
OUT="${2:-.}/$(date +%Y%m%d-%H%M%S)-geoloc.md"

command -v identify >/dev/null || { echo "identify (ImageMagick) is required" >&2; exit 1; }

# "45/1,28/1,392865/10000" + "N" -> signed decimal degrees
to_decimal() {
  awk -v v="$1" -v ref="$2" 'BEGIN {
    n = split(v, p, ",")
    d = 0
    for (i = 1; i <= n; i++) {
      split(p[i], r, "/")
      d += (r[2] == 0 ? 0 : r[1] / r[2]) / (60 ^ (i - 1))
    }
    if (ref == "S" || ref == "W") d = -d
    printf "%.6f", d
  }'
}

{
  echo "# $(date +%Y%m%d-%H%M%S) TAWCT Geoloc"
  echo ""
  echo "| Photo | Date | Name | Google Maps | Latitude | Longitude |"
  echo "|-------|------|------|-------------|----------|-----------|"
  shopt -s nullglob nocaseglob
  files=("$DIR"/*.jpg "$DIR"/*.jpeg)
  i=0
  for f in "${files[@]}"; do
    name=$(basename "$f")
    i=$((i + 1))
    echo "[$i/${#files[@]}] $name" >&2
    IFS='|' read -r taken lat latref lon lonref < <(
      identify -format '%[EXIF:DateTimeOriginal]|%[EXIF:GPSLatitude]|%[EXIF:GPSLatitudeRef]|%[EXIF:GPSLongitude]|%[EXIF:GPSLongitudeRef]' "$f" 2>/dev/null || true
    ) || true
    # "2019:07:30 23:13:20" -> "2019/07/30 23:13"
    date=""
    if [[ "${taken:-}" =~ ^([0-9]{4}):([0-9]{2}):([0-9]{2})\ ([0-9]{2}):([0-9]{2}) ]]; then
      date="${BASH_REMATCH[1]}/${BASH_REMATCH[2]}/${BASH_REMATCH[3]} ${BASH_REMATCH[4]}:${BASH_REMATCH[5]}"
    fi
    if [[ -n "${lat:-}" && -n "${lon:-}" ]]; then
      dlat=$(to_decimal "$lat" "$latref")
      dlon=$(to_decimal "$lon" "$lonref")
      echo "| $name | $date |  | [map](https://www.google.com/maps?q=$dlat,$dlon) | $dlat | $dlon |"
    else
      echo "| $name | $date |  |  |  |  |"
    fi
  done
} > "$OUT"

echo "Wrote $OUT"
