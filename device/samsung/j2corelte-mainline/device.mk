#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/samsung/j2corelte-mainline

# Inherit from mainline/common
$(call inherit-product, device/mainline/common/mainline_common.mk)

# AAPT
PRODUCT_AAPT_PREF_CONFIG := hdpi

# Bootanimation
TARGET_BOOTANIMATION_HALF_RES := true
TARGET_SCREEN_HEIGHT := 960
TARGET_SCREEN_WIDTH := 540

# Dalvik heap
$(call inherit-product, frameworks/native/build/phone-hdpi-dalvik-heap.mk)

# Bringup
TARGET_INITIAL_BRINGUP := true

# Display
TARGET_GRAPHICS := mesa
TARGET_GRAPHICS_EGL := mesa
TARGET_GRAPHICS_VULKAN := swiftshader
TARGET_GRAPHICS_ALLOCATOR_HAL := gralloc_gbm_mesa
TARGET_GRAPHICS_COMPOSER_HAL := drm_hwcomposer

# Hardware we do not have yet
TARGET_HAS_BATTERY := true
TARGET_HAS_VIBRATOR := false
TARGET_SUPPORTS_SUSPEND := false

# Images
# No super partition: the images are files inside userdata. The boot image is
# built because BOARD_BOOTIMAGE_PARTITION_SIZE is set.

# Init
PRODUCT_PACKAGES += \
    fstab.j2corelte \
    init.j2corelte.rc \
    ueventd.j2corelte.rc

PRODUCT_PACKAGES += \
    use_memfd.rc \
    zram.rc

PRODUCT_PACKAGES += \
    generic_init_first_stage

$(call soong_config_set_bool,generic_init,enabled,true)

# Kernel
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

# Permissions
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml

# Shipping API level
TARGET_FOLLOWS_LATEST_SHIPPING_API_LEVEL := true

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(DEVICE_PATH) \
    kernel/mainline/configs

# VINTF
TARGET_FOLLOWS_LATEST_VINTF_TARGET_LEVEL := true
