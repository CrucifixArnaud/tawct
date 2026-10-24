#!/usr/bin/env bash
set -euo pipefail

# Usage: scripts/rename-raw-picture.sh [-n] <table.md> <folder>
# Renames each <folder>/<Photo> to "<Name>.<ext>" using the table written by
# extract-geoloc.sh (columns: Photo | Date | Name | ...). Rows with an empty
# Name, or whose file is missing, are skipped. -n only prints what would happen.
DRY_RUN=0
args=()
for a in "$@"; do
  case "$a" in
    -n) DRY_RUN=1 ;;
    -*) echo "Unknown option: $a" >&2; exit 1 ;;
    *)  args+=("$a") ;;
  esac
done

TABLE="${args[0]:?Usage: $0 [-n] <table.md> <folder>}"
DIR="${args[1]:?Usage: $0 [-n] <table.md> <folder>}"

[[ -f "$TABLE" ]] || { echo "Table not found: $TABLE" >&2; exit 1; }
[[ -d "$DIR" ]] || { echo "Folder not found: $DIR" >&2; exit 1; }

trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

renamed=0
skipped=0

while IFS='|' read -r _ photo _ name _; do
  photo=$(trim "${photo:-}")
  name=$(trim "${name:-}")

  # keep only table rows: skip titles, blank lines, header and separator
  [[ -n "$photo" && "$photo" != "Photo" && "$photo" != -* ]] || continue

  if [[ -z "$name" ]]; then
    echo "skip (no name): $photo"
    skipped=$((skipped + 1))
    continue
  fi
  if [[ "$name" == */* ]]; then
    echo "skip (invalid name '$name'): $photo"
    skipped=$((skipped + 1))
    continue
  fi
  if [[ ! -f "$DIR/$photo" ]]; then
    echo "skip (not found): $photo"
    skipped=$((skipped + 1))
    continue
  fi

  ext="${photo##*.}"
  target="$name.$ext"
  if [[ "$photo" == "$target" ]]; then
    echo "skip (already named): $photo"
    skipped=$((skipped + 1))
    continue
  fi
  if [[ -e "$DIR/$target" ]]; then
    echo "skip (target exists): $photo -> $target"
    skipped=$((skipped + 1))
    continue
  fi

  echo "$photo -> $target"
  if [[ $DRY_RUN -eq 0 ]]; then
    mv -n -- "$DIR/$photo" "$DIR/$target"
  fi
  renamed=$((renamed + 1))
done < "$TABLE"

verb="renamed"
[[ $DRY_RUN -eq 1 ]] && verb="would rename"
echo "Done: $verb $renamed, skipped $skipped"
