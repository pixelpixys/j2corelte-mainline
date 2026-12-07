#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# The kernel is a prebuilt, so the build system cannot produce dtb.img from
# its source: install the DTB that was built next to it.

$(INSTALLED_DTBIMAGE_TARGET): $(DEVICE_PATH)/prebuilts/exynos7570-j2corelte.dtb
	$(call pretty,"Target dtb image: $@")
	cp $< $@
