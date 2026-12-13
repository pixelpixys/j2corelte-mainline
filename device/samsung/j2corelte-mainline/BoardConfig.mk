#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

USES_DEVICE_SAMSUNG_J2CORELTE := true

DEVICE_PATH := device/samsung/j2corelte-mainline

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := cortex-a53
TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := cortex-a53
TARGET_BOARD_PLATFORM := exynos7570
TARGET_BOOTLOADER_BOARD_NAME := exynos7570

# Inherit from mainline/common
include device/mainline/common/BoardConfigMainlineCommon.mk

# Boot image
# Samsung S-Boot reads a v0 image and expects the DTBH block after it; the
# header field at offset 40 holds the size of that block, not a header version.
BOARD_BOOT_HEADER_VERSION := 0
BOARD_CUSTOM_BOOTIMG := true
BOARD_CUSTOM_BOOTIMG_MK := $(DEVICE_PATH)/mkbootimg.mk
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_BASE := 0x10000000
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x01000000
BOARD_KERNEL_TAGS_OFFSET := 0x00000100
BOARD_KERNEL_IMAGE_NAME := Image
BOARD_INCLUDE_DTB_IN_BOOTIMG := true

# Boot parameters
# Samsung S-Boot passes only the 512-byte cmdline field of the boot header to
# the kernel, so everything Android needs has to fit in it: the common tree's
# parameter lists are written out here with the optional parts left out
# (firmware_class.path, log_buf_len, binder.impl=rust, init_fatal_pause,
# boot_devices).  ueventd finds the firmware directories itself, the C binder
# is enough, and a dying init panics anyway with panic=-1.
BOARD_KERNEL_CMDLINE := \
    androidboot.selinux=permissive \
    androidboot.apex.early_adbd=true \
    androidboot.verifiedbootstate=orange \
    androidboot.hardware=j2corelte \
    androidboot.android_dir_dev=PARTLABEL=USERDATA \
    androidboot.mount_system=imgs \
    androidboot.mount_userdata=bind_mount_dir \
    androidboot.mount_firmware=only_android_dir \
    rdinit=/system/bin/generic_init \
    binder.devices=binder,hwbinder,vndbinder \
    loop.max_part=7 \
    printk.devkmsg=on \
    audit=0 \
    panic=-1 \
    console=tty0 \
    clk_ignore_unused \
    pd_ignore_unused

# Display
TARGET_SCREEN_DENSITY := 240

# Filesystem
TARGET_USERIMAGES_SPARSE_EXT_DISABLED := true
TARGET_USERIMAGES_USE_EXT4 := true

# Kernel
# Built outside Lineage with the cross gcc (see README): the proven image is
# shipped as a prebuilt, so the build only produces the Android images.
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilts/Image
BOARD_CUSTOM_DTBIMG_MK := $(DEVICE_PATH)/dtbimg.mk
TARGET_KERNEL_VERSION := 6.12
TARGET_KERNEL_ARCH := arm64

# Partitions
# The images live as files in userdata, so they are sized to their contents
# instead of to the unused SYSTEM and VENDOR partitions.
BOARD_USES_METADATA_PARTITION := true
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEMIMAGE_EXTFS_INODE_COUNT := -1
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2684354560
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_EXTFS_INODE_COUNT := -1
BOARD_VENDORIMAGE_PARTITION_SIZE := 268435456
TARGET_COPY_OUT_VENDOR := vendor

# Properties
TARGET_VENDOR_PROP += $(DEVICE_PATH)/configs/properties/vendor.prop

BOARD_MESA3D_GALLIUM_DRIVERS := panfrost
