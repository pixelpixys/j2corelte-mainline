# Android device tree for Samsung Galaxy J2 Core (SM-J260F) on a mainline kernel

LineageOS 24.0 on top of `device/mainline/common`, with `generic_init` as the
first-stage init. The Android images are files inside the existing `userdata`
partition, so the Samsung partition table is not touched.

## Partition layout

| Partition | Size | Content |
|-----------|------|---------|
| `BOOT` (p10) | 32 MiB | kernel (prebuilt) + LineageOS ramdisk + DTBH block |
| `CACHE` (p20) | 40 MiB | unused by Android, kept for logs |
| `SYSTEM` (p25) | 2.1 GiB | unused |
| `USERDATA` (p26) | 4.6 GiB | ext4: `android/{system,vendor,metadata,userdata,firmware}` |

`generic_init` is told where things are through the kernel command line:

```
androidboot.android_dir_dev=PARTLABEL=USERDATA
androidboot.mount_system=imgs
androidboot.mount_userdata=bind_mount_dir
androidboot.mount_firmware=only_android_dir
```

`system.img` and `vendor.img` are mounted as loop devices, `/data` is a bind
mount of `android/userdata`, `/metadata` comes from `android/metadata`. There
is no super partition, so both images are sized to their contents.

## Kernel

The kernel is **not** built by LineageOS: the device tree ships
`prebuilts/Image` and `prebuilts/exynos7570-j2corelte.dtb`, built from the
mainline 6.12 tree in `kernel/samsung/j2corelte` with:

```
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- j2corelte_defconfig
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j$(nproc) Image exynos/exynos7570-j2corelte.dtb
```

Copy `arch/arm64/boot/Image` and
`arch/arm64/boot/dts/exynos/exynos7570-j2corelte.dtb` into `prebuilts/`.

Samsung S-Boot needs the vendor boot image layout: a v0 boot image followed by
a 2 KiB `DTBH` block and the DTB, with the size of that block written at
offset 40 of the boot header. `tools/mksamsungboot.py` produces exactly that
and reproduces the hand-packed image byte for byte.

## Build

```
source build/envsetup.sh
lunch lineage_j2corelte-userdebug
mka bootimage systemimage vendorimage
```

Outputs: `out/target/product/j2corelte/{boot,system,vendor}.img`.

## Install

`boot.img` goes to the `boot` partition. `system.img` and `vendor.img` are
copied as files into `android/` on `USERDATA` (p26), not written to the
`SYSTEM`/`VENDOR` partitions. `generic_init` also needs empty `metadata`,
`userdata` and `firmware` directories inside `android/`; `/metadata` must be
`root:system` (`0:1000`) mode `0771`. See the top-level README for the full TWRP commands.

`server/push-images.sh <out/target/product/j2corelte>` performs the copy and
creates those directories. It formats USERDATA as ext4 only with
`CONFIRM=yes`, which erases the existing images and data.
