#!/usr/bin/env bash
# scripts/prep_k10a40.sh
# Usage: bash scripts/prep_k10a40.sh [workspace_dir]
set -euo pipefail

WORKSPACE_DIR="${1:-${GITHUB_WORKSPACE:-$PWD}}"
DEVICE="${DEVICE:-K10a40}"
DEVICE_REL="device/lenovo/${DEVICE}"
VENDOR_REL="vendor/lenovo/${DEVICE}"
PRODUCT="lineage_${DEVICE}"

fail() { echo "::error::$*"; exit 1; }

cd "$WORKSPACE_DIR/lineage" || fail "No synced tree at $WORKSPACE_DIR/lineage"

# 1. Trees and required files
for f in "$DEVICE_REL/lineage.mk" \
         "$DEVICE_REL/AndroidProducts.mk" \
         "$DEVICE_REL/device_${DEVICE}.mk" \
         "$DEVICE_REL/BoardConfig.mk" \
         "$DEVICE_REL/vendorsetup.sh" \
         "$VENDOR_REL/${DEVICE}-vendor.mk"; do
  [ -f "$f" ] || fail "Missing $f"
done

# 2. Remove chat paste junk (code fences and citation tags)
JUNK='^[[:space:]]*```|\[cite:'
junk_files="$(grep -rIlE --exclude-dir=.git --exclude='*.md' "$JUNK" "$DEVICE_REL" "$VENDOR_REL" || true)"
if [ -n "$junk_files" ]; then
  echo "::warning::Paste junk found; cleaning for this run. Fix these files in GitHub:"
  echo "$junk_files"
  while IFS= read -r f; do
    sed -i -E '/^[[:space:]]*```/d; s/[[:space:]]*\[cite:[^]]*\]//g' "$f"
  done <<< "$junk_files"
fi

# 3. Convert CRLF line endings
crlf_files="$(find "$DEVICE_REL" "$VENDOR_REL" -type f \
  \( -name '*.mk' -o -name '*.sh' -o -name '*.rc' -o -name '*.prop' -o -name '*.bp' \) \
  -exec grep -l $'\r' {} + || true)"
if [ -n "$crlf_files" ]; then
  echo "::warning::CRLF line endings found; converting for this run:"
  echo "$crlf_files"
  while IFS= read -r f; do sed -i 's/\r$//' "$f"; done <<< "$crlf_files"
fi

# 4. Product sanity checks
grep -qE "^PRODUCT_NAME[[:space:]]*:=[[:space:]]*${PRODUCT}[[:space:]]*$" "$DEVICE_REL/lineage.mk" \
  || fail "$DEVICE_REL/lineage.mk must contain: PRODUCT_NAME := ${PRODUCT}"
grep -q "add_lunch_combo ${PRODUCT}-" "$DEVICE_REL/vendorsetup.sh" \
  || fail "vendorsetup.sh has no lunch combo for ${PRODUCT}"

# Same search that build/core/product_config.mk performs for lineage_* products
found="$(find device -path "*/${DEVICE}/lineage.mk")"
[ "$(printf '%s\n' "$found" | grep -c .)" -eq 1 ] \
  || fail "Expected exactly one */${DEVICE}/lineage.mk, found: ${found:-none}"

echo "[prep] OK: ${PRODUCT} -> ${found}"
