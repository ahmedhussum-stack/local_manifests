#!/usr/bin/env bash
set -euo pipefail

LINEAGE_DIR="$(cd "${1:-/home/runner/android/lineage}" && pwd)"
DEV="device/lenovo/K10a40"
VEN="vendor/lenovo/K10a40"
cd "$LINEAGE_DIR"

# Fail early if the trees did not sync. Never generate a fake product file.
for f in "$DEV/BoardConfig.mk" "$DEV/device_K10a40.mk" "$DEV/kernel" "$VEN/K10a40-vendor.mk"; do
  [ -f "$f" ] || { echo "ERROR: missing $f (check K10a40.xml)"; exit 1; }
done

# Strip CRLF from text build files
find "$DEV" "$VEN" -type f \( -name '*.mk' -o -name '*.te' -o -name '*.rc' -o -name '*.sh' \
  -o -name '*.prop' -o -name '*.fstab' -o -name 'fstab.*' -o -name '*.patch' \) \
  -exec sed -i 's/\r$//' {} +

# LineageOS 15.1 looks for device/*/K10a40/lineage.mk when you lunch lineage_K10a40
if [ ! -f "$DEV/lineage.mk" ]; then
  [ -f "$DEV/lineage_K10a40.mk" ] || { echo "ERROR: no $DEV/lineage.mk"; exit 1; }
  mv "$DEV/lineage_K10a40.mk" "$DEV/lineage.mk"
  printf 'PRODUCT_MAKEFILES := \\\n    $(LOCAL_DIR)/lineage.mk\n' > "$DEV/AndroidProducts.mk"
fi

# Apply the MediaTek source patches shipped in the device tree (safe to re-run)
apply_patch() {
  local repo_dir="$1" patch="$LINEAGE_DIR/$DEV/patches/$2"
  shift 2
  [ -f "$patch" ] || { echo "No $(basename "$patch") in this tree, skipping"; return 0; }
  if git -C "$repo_dir" apply --reverse --check "$@" "$patch" >/dev/null 2>&1; then
    echo "Already applied: $repo_dir"
  else
    git -C "$repo_dir" apply "$@" "$patch" || { echo "ERROR: patch failed in $repo_dir"; exit 1; }
    echo "Patched: $repo_dir"
  fi
}

apply_patch system/core       android_system_core.patch
apply_patch frameworks/native android_frameworks_native.patch
apply_patch frameworks/base   android_frameworks_base.patch
apply_patch frameworks/av     android_frameworks_av.patch
apply_patch hardware/ril      android_hardware_ril.patch
# The Android.mk hunks only add a log-suppression flag and do not match 15.1
apply_patch hardware/interfaces android_hardware_interfaces.patch \
  --exclude=audio/2.0/default/Android.mk

echo "Device and vendor trees ready."
