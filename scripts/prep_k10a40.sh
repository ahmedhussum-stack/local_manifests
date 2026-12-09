#!/usr/bin/env bash
set -euo pipefail
set -x

LINEAGE_DIR=""
for candidate in \
  "\${1:-}/lineage" \
  "\${GITHUB_WORKSPACE:-}/lineage" \
  "\$PWD/lineage" \
  "/home/runner/work/local_manifests/local_manifests/lineage"
do
  if [ -n "$candidate" ] && [ -d "$candidate" ]; then
    LINEAGE_DIR="\$candidate"
    break
  fi
done

if [ -z "\$LINEAGE_DIR" ]; then
  repo_parent="\$(find /home/runner/work -maxdepth 4 -name ".repo" -type d 2>/dev/null | head -n 1)"
  if [ -n "\$repo_parent" ]; then
    LINEAGE_DIR="$(dirname "$repo_parent")"
  fi
fi

if [ -z "$LINEAGE_DIR" ] \vert{}\vert{} [ ! -d "$LINEAGE_DIR" ]; then
  echo "::error::Could not locate synced lineage directory"
  exit 1
fi

echo "Using LINEAGE_DIR=\$LINEAGE_DIR"
cd "\$LINEAGE_DIR"

for dir in device/lenovo/K10a40 vendor/lenovo/K10a40; do
  if [ -d "\$dir" ]; then
    echo "=== Sanitizing \$dir ==="
    find "\$dir" -maxdepth 3 \(-name '* (*)*' -o -name '*_[0-9].mk' -o -name '*__[0-9]_*'\) -print -delete || true
    while IFS= read -r -d '' file; do
      sed -i 's/\r$//' "$file"
      sed -i -E '/^```/d; /\[cite: *[0-9, ]*\]/d' "$file"
    done < <(find "$dir" -not -path '*/.git/*' -type f \( -name '*.mk' -o -name '*.sh' -o -name '*.bp' -o -name '*.xml' -o -name '*.conf' -o -name '*.prop' \) -print0)
  fi
done

DEVICE_DIR="$LINEAGE_DIR/device/lenovo/K10a40"
if [ ! -d "$DEVICE_DIR" ]; then
  echo "::error::Missing $DEVICE_DIR after repo sync"
  exit 1
fi

cd "$DEVICE_DIR"

cat << 'EOF' > AndroidProducts.mk
PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/lineage_K10a40.mk

COMMON_LUNCH_CHOICES := \
    lineage_K10a40-user \
    lineage_K10a40-userdebug \
    lineage_K10a40-eng
EOF

cat << 'EOF' > lineage_K10a40.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_minimal.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)
$(call inherit-product-if-exists, build/target/product/go_defaults_common.mk)
$(call inherit-product-if-exists, build/target/product/go_defaults.mk)
$(call inherit-product, vendor/lineage/config/common.mk)
$(call inherit-product, device/lenovo/K10a40/device_K10a40.mk)

TARGET_SCREEN_WIDTH := 480
TARGET_SCREEN_HEIGHT := 854
TARGET_BOOTANIMATION_HALF_RES := true

PRODUCT_GMS_CLIENTID_BASE := android-lenovo

PRODUCT_DEVICE := K10a40
PRODUCT_NAME := lineage_K10a40
PRODUCT_BRAND := Lenovo
PRODUCT_MANUFACTURER := Lenovo
PRODUCT_MODEL := Lenovo K10a40
PRODUCT_RELEASE_NAME := K10a40

PRODUCT_PROPERTY_OVERRIDES += \
    ro.config.low_ram=true \
    dalvik.vm.heapsize=128m
EOF

grep -rn "PRODUCT_NAME" AndroidProducts.mk lineage_K10a40.mk || true
