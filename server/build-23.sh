#!/bin/bash
# Build LineageOS 23.2 (Android 16) for j2corelte on the shared server.
set -euo pipefail

BUILD_DIR=${BUILD_DIR:-$HOME/android/lineage-23}
BRANCH=lineage-23.2
ORG=https://raw.githubusercontent.com/me-cafebabe-aosp-mainline/local_manifests/$BRANCH
BUNDLE_DIR=$(cd "$(dirname "$0")/.." && pwd)
JOBS=${JOBS:-4}

echo "== build dir: $BUILD_DIR, branch: $BRANCH, jobs: $JOBS"

if ! command -v repo >/dev/null; then
    mkdir -p "$HOME/bin"
    curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o "$HOME/bin/repo"
    chmod +x "$HOME/bin/repo"
    export PATH="$HOME/bin:$PATH"
fi

echo "== repo init"
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"
repo init -u https://github.com/LineageOS/android.git -b "$BRANCH" --no-clone-bundle

echo "== local manifests"
mkdir -p .repo/local_manifests
for f in mainline-remotes.xml mainline.xml \
         mainline-dep-lineageos.xml mainline-dep-baylibre.xml; do
    curl -fsSL "$ORG/$f" -o ".repo/local_manifests/$f"
done

if [ "${SKIP_SYNC:-}" != yes ]; then
    echo "== repo sync (this takes a while)"
    repo sync -c -j"$JOBS" --force-sync --no-clone-bundle --no-tags
fi

echo "== device tree"
mkdir -p device/samsung
rm -rf device/samsung/j2corelte-mainline device/samsung/j2corelte
cp -a "$BUNDLE_DIR/device/samsung/j2corelte-mainline" device/samsung/
# board_config.mk looks up device/<vendor>/<TARGET_DEVICE>, so the dir must be named j2corelte
ln -sfn j2corelte-mainline device/samsung/j2corelte
# generic_init (images-in-userdata first stage, rdinit=/system/bin/generic_init)
# is 24.0-only. For 23.2 we boot these images with the existing 24.0 boot.img,
# so drop the module and its soong config.
sed -i '/generic_init_first_stage/d; /soong_config_set_bool,generic_init/d' \
    device/samsung/j2corelte-mainline/device.mk

echo "== AOSP cp2a fix: libjxl/dng_sdk got vendor_available, their deps did not"
python3 - <<'PY'
import re
targets = [
    ("external/skia/Android.bp", "libskia_skcms"),
    ("external/google-highway/Android.bp", "libhwy"),
    ("external/XMP-Toolkit-SDK/Android.bp", "zuid_md5"),
    ("external/XMP-Toolkit-SDK/Android.bp", "xmp_toolkit_sdk"),
]
for path, name in targets:
    src = open(path).read()
    m = re.search(r'name: "%s",\n' % re.escape(name), src)
    if not m or "vendor_available" in src[m.end():m.end() + 120]:
        continue
    src = src[:m.end()] + "    vendor_available: true,\n" + src[m.end():]
    open(path, "w").write(src)
    print("patched", path, name)
PY

echo "== build"
set +u
source build/envsetup.sh
lunch lineage_j2corelte-trunk_staging-userdebug
mka bootimage systemimage vendorimage -j"$JOBS"

OUT=$(get_build_var PRODUCT_OUT)
echo "== done: $OUT/{boot,system,vendor}.img"
ls -l "$OUT/boot.img" "$OUT/system.img" "$OUT/vendor.img"
