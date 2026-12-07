#!/usr/bin/env -S PYTHONPATH=../../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: 2024 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

from extract_utils.extract import extract_fns_user_type
from extract_utils.extract_pixel import (
    extract_pixel_factory_image,
    extract_pixel_firmware,
    pixel_factory_image_regex,
    pixel_firmware_regex,
)
from extract_utils.file import FileArgs, FileList
from extract_utils.fixups_blob import (
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.fixups_lib import (
    lib_fixup_remove_arch_suffix,
    lib_fixups,
    lib_fixups_user_type,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)

namespace_imports = [
    'hardware/google/av',
    'hardware/google/interfaces',
    'hardware/google/pixel',
]


def lib_fixup_vendor_suffix(lib: str, partition: str, *args, **kwargs):
    return f'{lib}_{partition}' if partition == 'vendor' else None


def lib_fixup_system_ext_suffix(lib: str, partition: str, *args, **kwargs):
    return f'{lib}_{partition}' if partition == 'system_ext' else None


lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
    (
        'com.google.edgetpu_app_service-V10-ndk',
        'com.google.edgetpu_vendor_service-V2-ndk',
        'vendor.google.whitechapel.audio.audioext@4.0',
        'vendor.google.whitechapel.audio.extension-V10-ndk',
        # MediaTek RIL libraries, shipped in both system_ext and vendor
        'libmipc',
        'libmtkproperty',
        'libmtkrillog',
        'libtrm',
    ): lib_fixup_vendor_suffix,
    (
        # Stock platform libraries shipped with the audio parser service
        'android.hardware.audio.common-V6-ndk',
        'android.hardware.audio.core-V5-ndk',
        'android.hardware.audio.core.sounddose-V5-ndk',
        'android.hardware.audio.effect-V5-ndk',
        'android.media.audio.common.types-V6-ndk',
        'android.media.audio.eraser.types-V3-ndk',
        # Stock system library that libMIPC-native needs, copied into system_ext
        'libprotobuf-cpp-lite-6.33.5-absl20260526',
    ): lib_fixup_system_ext_suffix,
    (
        'libclang_rt.hwasan-arm-android',
        'libclang_rt.hwasan-aarch64-android',
    ): lib_fixup_remove_arch_suffix,
}

blob_fixups: blob_fixups_user_type = {
    'product/etc/felica/common.cfg': blob_fixup()
        .patch_file('osaifu-keitai.patch'),
    'vendor/etc/init/init.storage.rc': blob_fixup()
        .regex_replace('ro.build.type=userdebug', 'ro.debuggable=1'),
    'system_ext/bin/hw/vendor.google.whitechapel.audio.hal.parserservice': blob_fixup()
        .replace_needed('av-audio-types-aidl-ndk.so', 'av-audio-types-aidl-ndk_stock.so'),
    'system_ext/lib64/av-audio-types-aidl-ndk_stock.so': blob_fixup()
        .fix_soname(),
    'vendor/bin/hw/android.hardware.composer.drm-hwc3-service': blob_fixup()
        .replace_needed('com.google.hardware.pixel.display-V24-ndk.so', 'com.google.hardware.pixel.display-V24-ndk_stock.so'),
    'vendor/lib64/com.google.hardware.pixel.display-V24-ndk_stock.so': blob_fixup()
        .fix_soname(),
}  # fmt: skip


stock_rust_dylibs = {
    'libandroid_logger': ['libenv_filter', 'liblog_rust', 'libstd'],
    'libanstyle': ['libstd'],
    'libbitflags': ['libstd'],
    'libclap_builder': ['libstrsim', 'libclap_lex', 'libanstyle', 'libstd'],
    'libclap_lex': ['libstd'],
    'libcommand_fds': ['libnix', 'libstd'],
    'libenv_filter': ['liblog_rust', 'libstd'],
    'liblog_rust': ['libstd'],
    'liblogger': ['libandroid_logger', 'libenv_filter', 'libstd'],
    'libneli': ['libstd'],
    'libnix': ['libbitflags', 'libstd'],
    'librustutils': ['libcommand_fds', 'liblog_rust', 'libstd'],
    'libstd': [],
    'libstrsim': ['libstd'],
}

stock_rust_users = {
    'vendor/bin/dump/dump_firmware': ['libstd'],
    'vendor/bin/fwtp_tool': ['libneli', 'libclap_builder', 'libstd'],
    'vendor/bin/gpuflag': ['libandroid_logger', 'librustutils', 'liblog_rust', 'libstd'],
    'vendor/bin/hw/init_citadel': ['liblogger', 'libclap_builder', 'librustutils', 'liblog_rust', 'libstd'],
    'vendor/bin/pixelmd': ['libstd'],
    'vendor/lib64/libepic_version_utils.dylib.so': ['libstd'],
    'vendor/lib64/libgpuflag_aconfig_rust.dylib.so': ['libstd'],
    'vendor/lib64/libgpuflag_img_aconfig_rust.dylib.so': ['libstd'],
}


def stock_rust_fixup(deps: list[str], fix_soname: bool = False) -> blob_fixup:
    fixup = blob_fixup()
    for dep in deps:
        fixup.replace_needed(f'{dep}.dylib.so', f'{dep}_stock.dylib.so')
    if fix_soname:
        fixup.fix_soname()
    return fixup


blob_fixups.update({
    f'vendor/lib64/{lib}_stock.dylib.so': stock_rust_fixup(deps, fix_soname=True)
    for lib, deps in stock_rust_dylibs.items()
})
blob_fixups.update({
    path: stock_rust_fixup(deps) for path, deps in stock_rust_users.items()
})

extract_fns: extract_fns_user_type = {
    pixel_factory_image_regex: extract_pixel_factory_image,
    pixel_firmware_regex: extract_pixel_firmware,
}

module = ExtractUtilsModule(
    'kodiak',
    'google',
    device_rel_path='device/google/spacecraft/kodiak',
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
    add_generated_carriersettings_file=True,
    add_firmware_proprietary_file=True,
    extract_fns=extract_fns,
)


def fix_vendor_file_list(file_list: FileList):
    module_suffix_file_paths = [
        'vendor/lib64/com.google.edgetpu_app_service-V10-ndk.so',
        'vendor/lib64/com.google.edgetpu_vendor_service-V2-ndk.so',
        'vendor/lib64/vendor.google.whitechapel.audio.audioext@4.0.so',
        'vendor/lib64/vendor.google.whitechapel.audio.extension-V10-ndk.so',
        'vendor/lib64/libmipc.so',
        'vendor/lib64/libmtkproperty.so',
        'vendor/lib64/libmtkrillog.so',
        'vendor/lib64/libtrm.so',
    ]

    for file_path in module_suffix_file_paths:
        try:
            file = file_list.get_file(file_path)
        except KeyError:
            print(f'warning: {file_path} not in the vendor file list')
            continue
        file.set_arg(FileArgs.MODULE_SUFFIX, '_vendor')

    for file_path in (
        'vendor/lib64/hw/libgsc_updater.so',
        'vendor/lib64/libphone_booth_model_darwinn.so',
    ):
        try:
            file = file_list.get_file(file_path)
        except KeyError:
            print(f'warning: {file_path} not in the vendor file list')
            continue
        file.set_arg(FileArgs.DISABLE_CHECKELF, True)


module.add_generated_proprietary_file(
    'proprietary-files-vendor.txt',
    partition='vendor',
    skip_file_list_name='skip-files-vendor.txt',
    fix_file_list=fix_vendor_file_list,
)

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
