#!/bin/sh
# SPM2: scan a volume and its six largest accessible direct subdirectories.
# No deletions of scanned data; writes only temporary files and destination SPM.
set -eu
export LC_ALL=C
root=${1:-/media/fat}
out=${2:-/media/fat/games/SpaceMap/SpaceMap.spm}
case "$root:$out" in /*:/*) ;; *) echo 'Use absolute paths' >&2; exit 1;; esac
[ -d "$root" ] || exit 1
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
t=$(mktemp -d)
tmp=
trap 'rm -rf "$t"; [ -z "$tmp" ] || rm -f "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
mkdir -p "$(dirname "$out")"
dev=$(stat -c %d "$root" 2>/dev/null || stat -f %d "$root")
: > "$t/index"
: > "$t/payload"
i=0
for p in "$root"/* "$root"/.[!.]* "$root"/..?*; do
 [ -d "$p" ] && [ ! -L "$p" ] || continue
 child=$(stat -c %d "$p" 2>/dev/null || stat -f %d "$p") || continue
 [ "$child" = "$dev" ] || continue
 # Store each path separately; filenames containing newlines are skipped.
 case "$p" in *'
'*) continue;; esac
 if du -skx "$p" > "$t/size" 2>/dev/null; then
  size=$(awk 'NR==1{print $1}' "$t/size")
  case "$size" in ''|*[!0-9]*) continue;; esac
  i=$((i+1))
  printf '%s' "$p" > "$t/path.$i"
  printf '%s %s\n' "$size" "$i" >> "$t/index"
 fi
done
scan() {
 SPACE_MAP_FOLDER="$2" sh "$here/space-map.sh" "$1" "$t/scope.spm" all >/dev/null || return 1
 for view in blocks radial list; do
  [ "$(wc -c < "$t/scope-$view.spm" | tr -d ' ')" = 966 ] || return 1
 done
 for view in blocks radial list; do
  tail -c +5 "$t/scope-$view.spm" | head -c 960 >> "$t/payload"
 done
}
scan "$root" 0
count=1
sort -nr "$t/index" | head -6 > "$t/top"
while read -r size id; do
 [ -n "$id" ] || continue
 p=$(cat "$t/path.$id")
 if scan "$p" 1; then count=$((count+1)); else echo "Skipped inaccessible folder: $p" >&2; fi
done < "$t/top"
[ "$(wc -c < "$t/payload" | tr -d ' ')" = "$((count*2880))" ] || exit 1
tmp=$(mktemp "${out}.tmp.XXXXXX")
printf SPM2 > "$tmp"
awk -v n="$count" 'BEGIN{printf "%c",n}' >> "$tmp"
cat "$t/payload" >> "$tmp"
od -An -v -tu1 "$t/payload" | awk -v s="$count" '{for(i=1;i<=NF;i++)s=(s+$i)%65536} END{printf "%c%c",s%256,int(s/256)}' >> "$tmp"
[ "$(wc -c < "$tmp" | tr -d ' ')" = "$((7+count*2880))" ] || exit 1
mv -f "$tmp" "$out"
tmp=
echo "Space Map bundle: $out ($count locations, 3 views each)"
