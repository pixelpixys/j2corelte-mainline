#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

ifeq ($(USES_DEVICE_SAMSUNG_J2CORELTE),true)

$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(PRODUCT_OUT)/kernel $(PRODUCT_OUT)/ramdisk.img $(INSTALLED_DTBIMAGE_TARGET)
	$(call pretty,"Target boot image (Samsung S-Boot): $@")
	python3 $(DEVICE_PATH)/tools/mksamsungboot.py \
	    --mkbootimg $(MKBOOTIMG) \
	    --kernel $(PRODUCT_OUT)/kernel \
	    --ramdisk $(PRODUCT_OUT)/ramdisk.img \
	    --dtb $(INSTALLED_DTBIMAGE_TARGET) \
	    --cmdline "$(BOARD_KERNEL_CMDLINE)" \
	    --out $@
	$(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE))

endif
