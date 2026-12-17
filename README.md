# j2corelte-mainline

Mainline Linux 6.12 device tree for the Samsung Galaxy J2 Core (SM-J260F,
Exynos 7570), for LineageOS 24.0.

The kernel is shipped as a prebuilt (`device/samsung/j2corelte-mainline/prebuilts/`)
because it is built outside Lineage with the cross gcc; the Android build only
produces `boot.img`, `system.img` and `vendor.img`.

## Layout

| Path | What |
|------|------|
| `device/samsung/j2corelte-mainline/` | the device tree; copy it to `device/samsung/` inside a LineageOS checkout |
| `server/server-setup.sh` | prepare a build machine, sync LineageOS 24.0 and build |
| `server/push-images.sh` | install the images on the phone from TWRP |

## Build

```sh
./server/server-setup.sh          # ~120 GB of sync + ~80 GB of output
```

It needs Ubuntu, ~300 GB of disk, 16 GB of swap and a `mainline`-group
manifest from `me-cafebabe-aosp-mainline`, which the script fetches.

The images land in `out/target/product/j2corelte/`.

## Install

From TWRP with adb:

```sh
adb shell "mount /data"
adb shell "df -h /data"   # must be USERDATA, not tmpfs
adb shell "mkdir -p /data/android/metadata /data/android/userdata /data/android/firmware"
adb shell "chown 0:1000 /data/android/metadata"
adb shell "chmod 0771 /data/android/metadata"

adb push system.img /data/android/system.img
adb push vendor.img /data/android/vendor.img
adb push boot.img /tmp/boot.img
adb shell "dd if=/tmp/boot.img of=/dev/block/mmcblk0p10 bs=1M && sync"
adb shell sync
adb reboot
```

`system.img` and `vendor.img` are files on `USERDATA` (p26), not images for
the `SYSTEM`/`VENDOR` partitions. `generic_init` also needs the empty
`metadata`, `userdata` and `firmware` directories; without them Android hangs
at the boot logo. `/metadata` must be `root:system` (`0:1000`) mode `0771`: `aconfigd` runs as user `system` and has to traverse into `/metadata/aconfig`, so `0770` breaks aconfig and `system_server` crash-loops at boot. The first boot after creating `metadata` fresh may restart `system_server` once; if it drops back to the boot animation, reboot again.

`server/push-images.sh <out/target/product/j2corelte>` performs the same steps.
It only formats USERDATA when run with `CONFIRM=yes`; formatting erases the
images and directories above.
