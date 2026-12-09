#!/usr/bin/env bash
set -euo pipefail

cd "\$1/lineage"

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

cd "$1/lineage/device/lenovo/K10a40"
echo "=== Files in device/lenovo/K10a40 ==="
ls -la

if [ ! -f AndroidProducts.mk ]; then
  cat << 'EOF' > AndroidProducts.mk
PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/lineage_K10a40.mk
EOF
fi

if [ ! -f lineage_K10a40.mk ]; then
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
elif ! grep -q "PRODUCT_NAME := lineage_K10a40" lineage_K10a40.mk; then
  echo "PRODUCT_NAME := lineage_K10a40" >> lineage_K10a40.mk
fi

grep -rn "PRODUCT_NAME" AndroidProducts.mk lineage_K10a40.mk || true
