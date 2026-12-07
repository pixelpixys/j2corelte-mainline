#!/bin/bash
# Prepare a fresh Linux server and build LineageOS 24.0 for j2corelte.
#
# Run from the directory that holds the bundle (device/ and server/):
#   ./server/server-setup.sh
#
# The tree is ~120 GB after sync and the build needs another ~80 GB.
set -euo pipefail

BUILD_DIR=${BUILD_DIR:-$HOME/android/lineage}
BRANCH=lineage-24.0
ORG=https://raw.githubusercontent.com/me-cafebabe-aosp-mainline/local_manifests/HEAD
BUNDLE_DIR=$(cd "$(dirname "$0")/.." && pwd)
JOBS=$(nproc)

echo "== build dir: $BUILD_DIR, jobs: $JOBS"

SUDO=""
if [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null; then SUDO=sudo; fi

if [ "${SKIP_DEPS:-}" != yes ] && command -v apt-get >/dev/null; then
    echo "== installing packages (SKIP_DEPS=yes to skip)"
    export DEBIAN_FRONTEND=noninteractive
    $SUDO apt-get update
    $SUDO apt-get install -y git-core gnupg flex bison build-essential zip curl \
        zlib1g-dev libc6-dev-i386 lib32ncurses5-dev x11proto-core-dev \
        libx11-dev lib32z1-dev libgl1-mesa-dev libxml2-utils xsltproc unzip \
        fontconfig python3 python-is-python3 rsync ccache
fi

if ! command -v repo >/dev/null; then
    echo "== installing repo"
    mkdir -p "$HOME/bin"
    curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o "$HOME/bin/repo"
    chmod +x "$HOME/bin/repo"
    export PATH="$HOME/bin:$PATH"
fi

echo "== repo init"
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"
repo init -u https://github.com/LineageOS/android.git -b "$BRANCH" --no-clone-bundle

# Only the mainline repositories: the org's manifest has groups for Qualcomm,
# virt, Xiaomi and kernel trees we do not build.
echo "== local manifests"
mkdir -p .repo/local_manifests
for f in mainline-remotes.xml mainline.xml mainline-external.xml \
         mainline-dep-lineageos.xml mainline-dep-baylibre.xml; do
    curl -fsSL "$ORG/$f" -o ".repo/local_manifests/$f"
done

echo "== repo sync (this takes a while)"
repo sync -c -j"$JOBS" --force-sync --no-clone-bundle --no-tags

echo "== device tree"
mkdir -p device/samsung
rm -rf device/samsung/j2corelte-mainline
cp -a "$BUNDLE_DIR/device/samsung/j2corelte-mainline" device/samsung/

echo "== build"
source build/envsetup.sh
lunch lineage_j2corelte-userdebug
mka bootimage systemimage vendorimage -j"$JOBS"

OUT=$(get_build_var PRODUCT_OUT)
echo "== done: $OUT/{boot,system,vendor}.img"
ls -l "$OUT/boot.img" "$OUT/system.img" "$OUT/vendor.img"
