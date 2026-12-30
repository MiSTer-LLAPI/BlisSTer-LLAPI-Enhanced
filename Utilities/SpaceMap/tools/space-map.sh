#!/bin/sh
# Read-only scan, except for writing the requested report.
set -eu
export LC_ALL=C
root=${1:-/media/fat}
out=${2:-/media/fat/SpaceMap.spm}
mode=${3:-blocks}
case "$mode" in blocks|radial|list|all) ;; *) echo 'Use blocks, radial, list or all' >&2; exit 1;; esac
case "$root:$out" in /*:/*) ;; *) exit 1;; esac
[ -d "$root" ] || exit 1
t=$(mktemp -d)
tmp=
trap 'rm -rf "$t"; [ -z "$tmp" ] || rm -f "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
df -Pk "$root" > "$t/df"
awk 'NR==2 && $2~/^[0-9]+$/ && $3~/^[0-9]+$/ && $4~/^[0-9]+$/ {print $2,$3,$4;ok=1} END{if(!ok)exit 1}' "$t/df" > "$t/usage"
read -r total used free < "$t/usage"
[ "$total" -gt 0 ] || exit 1
if [ "${SPACE_MAP_FOLDER:-0}" = 1 ]; then
 du -skx "$root" > "$t/folder"
 total=$(awk 'NR==1 && $1~/^[0-9]+$/ {print $1}' "$t/folder")
 [ -n "$total" ] || exit 1
 [ "$total" -gt 0 ] || total=1
 used=$total
 free=0
fi
: > "$t/dirs"
errors=0
dev=$(stat -c %d "$root" 2>/dev/null || stat -f %d "$root")
for p in "$root"/* "$root"/.[!.]* "$root"/..?*; do
 [ -d "$p" ] && [ ! -L "$p" ] || continue
 child=$(stat -c %d "$p" 2>/dev/null || stat -f %d "$p")
 [ "$dev" = "$child" ] || continue
 if du -skx "$p" > "$t/one" 2>/dev/null; then
  size=$(awk 'NR==1{print $1}' "$t/one")
  name=$(basename "$p" | tr '\n\r\t' '   ' | tr '[:lower:]' '[:upper:]' | tr -cd 'A-Z0-9 ._()-')
  case "$size" in ''|*[!0-9]*) errors=1;; *) printf '%s\t%s\n' "$size" "$name" >> "$t/dirs";; esac
 else errors=1; fi
done
sort -nr "$t/dirs" > "$t/sorted"
labelroot=$root
if [ "${SPACE_MAP_FOLDER:-0}" = 1 ]; then labelroot=$(basename "$root"); fi
label=$(printf '%s' "$labelroot" | tr '[:lower:]' '[:upper:]' | tr -cd 'A-Z0-9 /._()-')
generate() {
view=$1
dest=$2
awk -v total="$total" -v used="$used" -v free="$free" -v label="$label" -v errors="$errors" -v mode="$view" -v folder="${SPACE_MAP_FOLDER:-0}" -f "$(dirname "$0")/spaces-layout.awk" "$t/sorted" > "$t/cells"
[ "$(wc -c < "$t/cells" | tr -d ' ')" = 960 ] || exit 1
tmp=$(mktemp "${dest}.tmp.XXXXXX")
printf SPM1 > "$tmp"
cat "$t/cells" >> "$tmp"
od -An -v -tu1 "$t/cells" | awk '{for(i=1;i<=NF;i++)s=(s+$i)%65536} END{printf "%c%c",s%256,int(s/256)}' >> "$tmp"
[ "$(wc -c < "$tmp" | tr -d ' ')" = 966 ] || exit 1
mv -f "$tmp" "$dest"
tmp=
echo "Space Map report: $dest"
}
if [ "$mode" = all ]; then
 base=${out%.spm}
 for view in blocks radial list; do generate "$view" "$base-$view.spm"; done
else generate "$mode" "$out"; fi
