#!/usr/bin/env python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Pack a Samsung S-Boot image: a v0 Android boot image followed by a DTBH
# block and the DTB.  S-Boot reads the size of the DTBH block from the boot
# header field at offset 40, which mkbootimg writes as header_version.

import argparse
import os
import struct
import subprocess
import tempfile

# Boot header layout of the Samsung fork: the field at offset 40 is the size
# of the DTB block, not the Android header version.
DTB_SIZE_OFFSET = 40
DTBH_SIZE = 2048


def build_dtbh(dtb_len):
    """The 2 KiB DTBH block: magic, version 2, one entry, then the DTB."""
    block = bytearray(DTBH_SIZE)
    block[0:4] = b"DTBH"
    struct.pack_into("<I", block, 4, 2)         # version
    struct.pack_into("<I", block, 8, 1)         # entry count
    struct.pack_into("<I", block, 12, 0x1d92)   # SoC: Exynos 7570
    struct.pack_into("<I", block, 16, 0x50a6)   # board
    struct.pack_into("<I", block, 20, 0x217584da)
    struct.pack_into("<I", block, 28, 0xff)
    struct.pack_into("<I", block, 32, DTBH_SIZE)
    struct.pack_into("<I", block, 36, dtb_len)
    return bytes(block)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--mkbootimg", required=True)
    ap.add_argument("--kernel", required=True)
    ap.add_argument("--ramdisk", required=True)
    ap.add_argument("--dtb", required=True)
    ap.add_argument("--cmdline", default="")
    ap.add_argument("--out", required=True)
    args = ap.parse_args()

    dtb = open(args.dtb, "rb").read()
    dtb += b"\x00" * ((2048 - len(dtb) % 2048) % 2048)

    # S-Boot only reads the first 512 bytes of the header's cmdline field.
    if len(args.cmdline) > 511:
        raise SystemExit(f"cmdline is {len(args.cmdline)} bytes, 511 fit")

    with tempfile.TemporaryDirectory() as tmp:
        plain = os.path.join(tmp, "boot.img")
        subprocess.run([
            args.mkbootimg,
            "--kernel", args.kernel,
            "--ramdisk", args.ramdisk,
            "--base", "0x10000000",
            "--kernel_offset", "0x00008000",
            "--ramdisk_offset", "0x01000000",
            "--tags_offset", "0x00000100",
            "--pagesize", "2048",
            "--cmdline", args.cmdline,
            "--output", plain,
        ], check=True)
        boot = bytearray(open(plain, "rb").read())

    dtb_block = build_dtbh(len(dtb)) + dtb
    struct.pack_into("<I", boot, DTB_SIZE_OFFSET, len(dtb_block))

    with open(args.out, "wb") as f:
        f.write(boot)
        f.write(dtb_block)


if __name__ == "__main__":
    main()
