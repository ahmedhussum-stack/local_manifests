#!/usr/bin/env bash
set -euo pipefail

LINEAGE_DIR="${1:-/home/runner/android/lineage}"
DEV_DIR="$LINEAGE_DIR/device/lenovo/K10a40"

mkdir -p "$DEV_DIR"

# If an existing lineage_*.mk exists, include/copy it; otherwise create a standard LineageOS 15.1 product mk
if [ ! -f "$DEV_DIR/lineage.mk" ]; then
  EXISTING_MK=""
  for cand in "$DEV_DIR/lineage_K10a40.mk" "$DEV_DIR/full_K10a40.mk" "$DEV_DIR/aosp_K10a40.mk"; do
    if [ -f "$cand" ]; then
      EXISTING_MK="$(basename "$cand")"
      break
    fi
  done

  if [ -n "$EXISTING_MK" ]; then
    cat > "$DEV_DIR/lineage.mk" <<EOF
\$(call inherit-product, device/lenovo/K10a40/$EXISTING_MK)
PRODUCT_NAME := lineage_K10a40
PRODUCT_DEVICE := K10a40
PRODUCT_BRAND := lenovo
PRODUCT_MODEL := Lenovo K10a40
PRODUCT_MANUFACTURER := lenovo
EOF
  else
    cat > "$DEV_DIR/lineage.mk" <<'EOF'
# Inherit from AOSP / LineageOS phone base
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base_telephony.mk)

# Inherit from common LineageOS config
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Inherit device configuration if present
-include device/lenovo/K10a40/BoardConfig.mk
-include device/lenovo/K10a40/device.mk

PRODUCT_NAME := lineage_K10a40
PRODUCT_DEVICE := K10a40
PRODUCT_BRAND := lenovo
PRODUCT_MODEL := Lenovo K10a40
PRODUCT_MANUFACTURER := lenovo
EOF
  fi
fi

# Ensure AndroidProducts.mk references lineage.mk so lunch finds lineage_K10a40-userdebug
if [ ! -f "$DEV_DIR/AndroidProducts.mk" ]; then
  cat > "$DEV_DIR/AndroidProducts.mk" <<'EOF'
PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/lineage.mk
EOF
elif ! grep -q "lineage.mk" "$DEV_DIR/AndroidProducts.mk"; then
  printf '\nPRODUCT_MAKEFILES += \\\n    $(LOCAL_DIR)/lineage.mk\n' >> "$DEV_DIR/AndroidProducts.mk"
fi

echo "Prepared $DEV_DIR/lineage.mk and AndroidProducts.mk"
