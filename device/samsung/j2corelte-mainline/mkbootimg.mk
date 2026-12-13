#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

ifeq ($(USES_DEVICE_SAMSUNG_J2CORELTE),true)

$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(PRODUCT_OUT)/kernel $(PRODUCT_OUT)/ramdisk.img $(DEVICE_PATH)/prebuilts/exynos7570-j2corelte.dtb
	$(call pretty,"Target boot image (Samsung S-Boot): $@")
	python3 $(DEVICE_PATH)/tools/mksamsungboot.py \
	    --mkbootimg $(MKBOOTIMG) \
	    --kernel $(PRODUCT_OUT)/kernel \
	    --ramdisk $(PRODUCT_OUT)/ramdisk.img \
	    --dtb $(DEVICE_PATH)/prebuilts/exynos7570-j2corelte.dtb \
	    --cmdline "$(BOARD_KERNEL_CMDLINE)" \
	    --out $@
	$(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE))

endif
