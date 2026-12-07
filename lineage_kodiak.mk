#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-FileCopyrightText: The Calyx Institute
# SPDX-License-Identifier: Apache-2.0
#

# Inherit some common stuff
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Inherit device configuration
DEVICE_CODENAME := kodiak
DEVICE_PATH := device/google/spacecraft
VENDOR_PATH := vendor/google/kodiak
$(call inherit-product, $(DEVICE_PATH)/aosp_$(DEVICE_CODENAME).mk)

# Inherit some common Evolution X stuff
$(call inherit-product, device/google/malibu/evolution_common.mk)

# Device identifier. This must come after all inclusions
PRODUCT_NAME := lineage_$(DEVICE_CODENAME)
PRODUCT_SYSTEM_BRAND := google
PRODUCT_SYSTEM_MANUFACTURER := Google
PRODUCT_SYSTEM_NAME := generic_system_google

# Boot animation
TARGET_SCREEN_HEIGHT := 2992
TARGET_SCREEN_WIDTH := 1344

STOCK_BUILD_ID := CP4A.261205.008.B2
STOCK_BUILD_NUMBER := 16937301
ifeq ($(STOCK_BUILD_NUMBER),STOCK_INCREMENTAL)
$(warning lineage_kodiak.mk: STOCK_BUILD_NUMBER is not set, run extract-stock-kernel.py --update-fingerprint)
endif

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="kodiak-user 17 $(STOCK_BUILD_ID) $(STOCK_BUILD_NUMBER) release-keys" \
    BuildSystemDesc="generic_system_google-user 17 $(STOCK_BUILD_ID) $(STOCK_BUILD_NUMBER) release-keys" \
    BuildFingerprint=google/kodiak/kodiak:17/$(STOCK_BUILD_ID)/$(STOCK_BUILD_NUMBER):user/release-keys \
    BuildSystemFingerprint=google/generic_system_google/generic:17/$(STOCK_BUILD_ID)/$(STOCK_BUILD_NUMBER):user/release-keys \
    DeviceProduct=$(DEVICE_CODENAME)

$(call inherit-product, $(VENDOR_PATH)/$(DEVICE_CODENAME)-vendor.mk)
