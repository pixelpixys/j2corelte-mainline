#!/bin/bash
# Build LineageOS 22.2 (Android 15) for j2corelte on the shared server.
# Boot these images with the existing 24.0 boot.img (generic_init mounts them).
set -euo pipefail

BUILD_DIR=${BUILD_DIR:-$HOME/android/lineage-22}
BRANCH=lineage-22.2
BUNDLE_DIR=$(cd "$(dirname "$0")/.." && pwd)
JOBS=${JOBS:-4}

echo "== build dir: $BUILD_DIR, branch: $BRANCH, jobs: $JOBS"

echo "== repo init"
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"
repo init -u https://github.com/LineageOS/android.git -b "$BRANCH" --no-clone-bundle

echo "== local manifests"
mkdir -p .repo/local_manifests
cp -f "$BUNDLE_DIR/server/local_manifests-22.2/mainline.xml" .repo/local_manifests/

if [ "${SKIP_SYNC:-}" != yes ]; then
    echo "== repo sync (incremental)"
    repo sync -c -j8 --force-sync --no-clone-bundle --no-tags
fi

echo "== device tree"
mkdir -p device/samsung
rm -rf device/samsung/j2corelte-mainline device/samsung/j2corelte
cp -a "$BUNDLE_DIR/device/samsung/j2corelte-mainline" device/samsung/
ln -sfn j2corelte-mainline device/samsung/j2corelte
# 24.0-only generic first stage; these images boot from the 24.0 boot.img
sed -i '/generic_init_first_stage/d; /soong_config_set_bool,generic_init/d' \
    device/samsung/j2corelte-mainline/device.mk
# 22.2 graphics stack: gbm gralloc is called "gbm" there, not "gralloc_gbm_mesa"
sed -i 's/TARGET_GRAPHICS_ALLOCATOR_HAL := gralloc_gbm_mesa/TARGET_GRAPHICS_ALLOCATOR_HAL := gbm/' \
    device/samsung/j2corelte-mainline/device.mk

echo "== build"
set +u
source build/envsetup.sh
lunch lineage_j2corelte-userdebug
mka systemimage vendorimage -j"$JOBS" || {
    # Android 15+ may require the <product>-<release>-<variant> form
    lunch lineage_j2corelte-trunk_staging-userdebug
    mka systemimage vendorimage -j"$JOBS"
}

OUT=$(get_build_var PRODUCT_OUT)
echo "== done: $OUT/{system,vendor}.img"
ls -l "$OUT/system.img" "$OUT/vendor.img"
