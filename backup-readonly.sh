#!/bin/sh
# Read-only backup from the running, rooted phone. No partition writes.
set -eu
command -v adb >/dev/null
adb get-state >/dev/null
slot=$(adb shell getprop ro.boot.slot_suffix | tr -d '\r\n')
case "$slot" in _a|_b) ;; *) echo "Unknown slot: $slot" >&2; exit 1;; esac
dest="Feather-rollback$(date +%Y%m%d-%H%M%S)"
mkdir "$dest"
printf '%s\n' "$slot" > "$dest/slot.txt"
adb shell getprop > "$dest/getprop.txt"
adb shell uname -a > "$dest/uname.txt"
adb shell su -c id | grep -q 'uid=0'
for part in boot vendor_boot dtbo; do
  block="/dev/block/by-name/$part$slot"
  size=$(adb shell su -c "blockdev --getsize64 $block" | tr -d '\r\n')
  case "$size" in ''|*[!0-9]*) echo "Cannot determine $block size" >&2; exit 1;; esac
  [ "$size" -gt 0 ]
  adb exec-out su -c "cat $block" > "$dest/$part$slot.img"
  actual=$(wc -c < "$dest/$part$slot.img" | tr -d ' ')
  [ "$actual" = "$size" ] || { echo "Truncated backup: $part" >&2; exit 1; }
done
(cd "$dest" && shasum -a 256 ./*.img > SHA256SUMS)
echo "Backup complete: $dest (slot $slot). Keep this folder outside the phone."
