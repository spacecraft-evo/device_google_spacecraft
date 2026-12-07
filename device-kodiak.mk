#
# SPDX-FileCopyrightText: 2021 The Android Open-Source Project
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-FileCopyrightText: The Calyx Institute
# SPDX-License-Identifier: Apache-2.0
#

# Kernel
TARGET_LINUX_KERNEL_VERSION ?= 6.12
TARGET_KERNEL_DEVICE := spacecraft
TARGET_KERNEL_DIR := device/google/$(TARGET_KERNEL_DEVICE)-kernels/$(TARGET_LINUX_KERNEL_VERSION)

ifneq ($(TARGET_BOOTS_16K),true)
ifneq ($(wildcard $(TARGET_KERNEL_DIR)/16kb/),)
PRODUCT_16K_DEVELOPER_OPTION := true
endif
endif

# Inherit from malibu
include device/google/malibu/common.mk

# Audio
PRODUCT_COPY_FILES += \
    frameworks/av/services/audiopolicy/config/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/config/default_volume_tables.xml

# Framework resources
$(call soong_config_set,framework_res,stable_ids,device/google/spacecraft/kodiak/framework-res-stable-ids.txt)

# IMS
PRODUCT_PACKAGES += \
    android.hardware.telephony.ims.prebuilt.xml

# Overlays
DEVICE_PACKAGE_OVERLAYS += $(DEVICE_PATH)/overlay-evolution

PRODUCT_PACKAGES += \
    FrameworkResOverlayProductSpacecraft \
    FrameworkResOverlayVendorSpacecraft \
    PixelNfcOverlaySpacecraft \
    SafetyRegulatoryInfoOverlayProductSpacecraft \
    SystemUIGoogleOverlayVendorSpacecraft

PRODUCT_PACKAGES += \
    DMServiceOverlayVendorKodiak \
    FrameworkResOverlayProductKodiak \
    FrameworkResOverlayVendorKodiak \
    PixelDisplayServiceOverlayProductKodiak \
    PixelNfcOverlayKodiak \
    PixelSystemServiceOverlayProductKodiak \
    PixelUwbOverlayPKK4 \
    PixelWifiOverlay2026Kodiak \
    SettingsKodiakOverlay \
    SystemUIGoogleOverlayVendorKodiak

PRODUCT_PACKAGES += \
    ApertureOverlayKodiak

# PowerShare
include hardware/google/pixel/powershare/device.mk

# Preinstalled packages
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/sysconfig/preinstalled-packages-prebuilt-product.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/preinstalled-packages-prebuilt-product.xml \
    $(DEVICE_PATH)/sysconfig/preinstalled-packages-prebuilt-system_ext.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/sysconfig/preinstalled-packages-prebuilt-system_ext.xml

# Properties
TARGET_PRODUCT_PROP += $(DEVICE_PATH)/$(DEVICE_CODENAME)/product.prop
TARGET_SYSTEM_EXT_PROP += $(DEVICE_PATH)/$(DEVICE_CODENAME)/system_ext.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/$(DEVICE_CODENAME)/vendor.prop

# Recovery
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/recovery/init.recovery.device.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.kodiak.rc

# Satellite
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/conf/allowlist_satellite.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/allowlist_satellite.xml \
    frameworks/native/data/etc/android.hardware.telephony.satellite.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/android.hardware.telephony.satellite.xml

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(DEVICE_PATH)

# Thread HAL
PRODUCT_PACKAGES += \
    com.android.hardware.threadnetwork

$(call soong_config_set,threadnetwork_apex,init_rc_namespace,device/google/spacecraft)

# VINTF
DEVICE_PRODUCT_COMPATIBILITY_MATRIX_FILE += \
    $(DEVICE_PATH)/vintf/device_framework_matrix_product.xml
