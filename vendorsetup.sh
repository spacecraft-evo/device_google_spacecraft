#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

spacecraft_apply_patches() {
    local top patches_dir patch project subject
    top="$(gettop)"
    patches_dir="$top/device/google/spacecraft/patches"
    [ -d "$patches_dir" ] || return 0

    while IFS= read -r patch; do
        project="${patch#"$patches_dir"/}"
        project="${project%/*}"
        if [ ! -d "$top/$project/.git" ] && [ ! -f "$top/$project/.git" ]; then
            echo "spacecraft: $project not found, $(basename "$patch") not applied" >&2
            continue
        fi
        subject="$(sed -n 's/^Subject: \[PATCH[^]]*\] //p' "$patch" | head -n 1)"
        if git -C "$top/$project" log --format=%s -n 100 | grep -qxF "$subject"; then
            continue
        fi
        if GIT_COMMITTER_NAME="spacecraft vendorsetup" \
                GIT_COMMITTER_EMAIL="spacecraft@localhost" \
                git -C "$top/$project" am -q "$patch"; then
            echo "spacecraft: applied $(basename "$patch") to $project"
        else
            git -C "$top/$project" am --abort >/dev/null 2>&1
            echo "spacecraft: WARNING: $(basename "$patch") does not apply to $project" >&2
            echo "spacecraft: the build will go on without it, see PORTING-PIXEL11.md" >&2
        fi
    done < <(find "$patches_dir" -name '*.patch' -type f | sort)
}

spacecraft_apply_patches
unset -f spacecraft_apply_patches
