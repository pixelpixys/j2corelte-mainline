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
