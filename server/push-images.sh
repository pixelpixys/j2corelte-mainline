#!/bin/bash
# Install a built image set on the phone from TWRP.
#
#   ./server/push-images.sh /path/to/out/target/product/j2corelte
#
# Formatting USERDATA destroys everything on it, including the old Android
# installation.  Run with CONFIRM=yes to do that; without it the script only
# copies the files into an already formatted partition.
set -euo pipefail

OUT=${1:?usage: push-images.sh <product out dir>}
USERDATA=/dev/block/mmcblk0p26
BOOT=/dev/block/mmcblk0p10

for f in boot.img system.img vendor.img; do
    [ -f "$OUT/$f" ] || { echo "missing $OUT/$f"; exit 1; }
done

adb get-state >/dev/null || { echo "no device (TWRP?)"; exit 1; }

if [ "${CONFIRM:-}" = yes ]; then
    echo "== formatting USERDATA as ext4 (destroys Android and data)"
    adb shell "mke2fs -t ext4 -F -L userdata $USERDATA"
fi

echo "== creating the android directory"
adb shell "mkdir -p /tmp/u && mount -t ext4 $USERDATA /tmp/u &&
           mkdir -p /tmp/u/android/metadata /tmp/u/android/userdata /tmp/u/android/firmware &&
           chown 0:1000 /tmp/u/android/metadata && chmod 0771 /tmp/u/android/metadata"

echo "== copying images (system.img is the slow one)"
adb push "$OUT/system.img" /tmp/u/android/system.img
adb push "$OUT/vendor.img" /tmp/u/android/vendor.img
adb shell "umount /tmp/u && sync"

echo "== flashing boot.img"
adb push "$OUT/boot.img" /tmp/boot.img
adb shell "dd if=/tmp/boot.img of=$BOOT bs=1M && sync && rm /tmp/boot.img"

echo "== done, rebooting"
adb reboot
