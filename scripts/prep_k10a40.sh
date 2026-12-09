#!/usr/bin/env bash
# scripts/prep_k10a40.sh
# Usage: bash scripts/prep_k10a40.sh [workspace_dir]
set -euo pipefail

WORKSPACE_DIR="${1:-${GITHUB_WORKSPACE:-$PWD}}"
DEVICE="${DEVICE:-K10a40}"
DEVICE_REL="device/lenovo/${DEVICE}"
VENDOR_REL="vendor/lenovo/${DEVICE}"
PRODUCT="lineage_${DEVICE}"

log()  { echo "[prep] $*"; }
fail() { echo "::error::$*"; exit 1; }

# ---------------------------------------------------------------- 1. locate
LINEAGE_DIR=""
for candidate in \
    "${LINEAGE_DIR_OVERRIDE:-}" \
    "$WORKSPACE_DIR/lineage" \
    "$WORKSPACE_DIR/lineage-15.1" \
    "$WORKSPACE_DIR/android/lineage" \
    "$WORKSPACE_DIR/../lineage" \
    "${HOME:-/home/runner}/lineage" \
    "${HOME:-/home/runner}/lineage-15.1" \
    "${HOME:-/home/runner}/android"
do
  if [ -n "$candidate" ] && [ -d "$candidate/.repo" ]; then
    LINEAGE_DIR="$(cd "$candidate" && pwd)"
    break
  fi
done

if [ -z "$LINEAGE_DIR" ]; then
  repo_dir="$(find "$WORKSPACE_DIR" "${HOME:-/home/runner}" -maxdepth 6 -type d -name .repo 2>/dev/null | head -n 1 || true)"
  if [ -n "$repo_dir" ]; then
    LINEAGE_DIR="$(cd "$(dirname "$repo_dir")" && pwd)"
  fi
fi

if [ -z "$LINEAGE_DIR" ] || [ ! -d "$LINEAGE_DIR" ]; then
  echo "[prep] Workspace listing ($WORKSPACE_DIR):"
  ls -la "$WORKSPACE_DIR" 2>/dev/null || true
  echo "[prep] Home listing (${HOME:-/home/runner}):"
  ls -la "${HOME:-/home/runner}" 2>/dev/null || true
  fail "Could not locate the synced LineageOS tree (no .repo directory found under $WORKSPACE_DIR or ${HOME:-/home/runner})"
fi

log "LineageOS tree: $LINEAGE_DIR"
cd "$LINEAGE_DIR"

# ---------------------------------------------------------------- 2. trees exist
[ -d "$DEVICE_REL" ] || { ls -la device/lenovo 2>/dev/null || true; fail "Missing $DEVICE_REL - check K10a40.xml and that repo sync fetched it"; }
[ -d "$VENDOR_REL" ] || { ls -la vendor/lenovo 2>/dev/null || true; fail "Missing $VENDOR_REL - check K10a40.xml and that repo sync fetched it"; }
log "device tree and vendor tree are present"

# ---------------------------------------------------------------- 3. restore misnamed files
restore_name() {
  local dir="$1" name="$2"
  [ -f "$dir/$name" ] && return 0
  local base="${name%.*}" ext="${name##*.}"
  local -a found=()
  while IFS= read -r f; do found+=("$f"); done < <(
    find "$dir" -maxdepth 1 -type f \
      \( -name "$base (*).$ext" -o -name "${base}_[0-9].$ext" -o -name "${base}__[0-9]_.$ext" \) | sort)
  if [ "${#found[@]}" -eq 1 ]; then
    echo "::warning::$dir/$name is missing; using '${found[0]}' instead. Rename it in the repo!"
    cp -f "${found[0]}" "$dir/$name"
  else
    echo "::error::$dir/$name is missing (candidates found: ${#found[@]})"
    [ "${#found[@]}" -gt 0 ] && printf '   %s\n' "${found[@]}"
    return 1
  fi
}

for f in AndroidProducts.mk "${PRODUCT}.mk" "device_${DEVICE}.mk" BoardConfig.mk vendorsetup.sh; do
  restore_name "$DEVICE_REL" "$f" || exit 1
done
restore_name "$VENDOR_REL" "${DEVICE}-vendor.mk" || exit 1

# ---------------------------------------------------------------- 4. sanitize
junk_files="$(grep -rIlE --exclude-dir=.git --exclude='*.md' '^[[:space:]]*```|\[cite:' "$DEVICE_REL" "$VENDOR_REL" 2>/dev/null || true)"
if [ -n "\$junk_files" ]; then
  echo "::warning::Paste junk found in the repo files below - fix it in GitHub too; cleaning it for this run:"
  grep -rInE --exclude-dir=.git --exclude='*.md' '^[[:space:]]*```|\[cite:' "$DEVICE_REL" "$VENDOR_REL" 2>/dev/null || true
  while IFS= read -r f; do
    sed -i -E '/^[[:space:]]*```[A-Za-z0-9_-]*[[:space:]]*(\[cite:[^]]*\])?[[:space:]]*\$/d; s/[[:space:]]*\[cite:[^]]*\]//g' "\$f"
  done <<< "\$junk_files"
  if grep -rInE --exclude-dir=.git --exclude='*.md' '^[[:space:]]*```|\[cite' "$DEVICE_REL" "$VENDOR_REL"; then
    fail "Paste junk is still present after cleaning (lines shown above) - edit those files by hand"
  fi
fi

crlf_files="$(find "$DEVICE_REL" "$VENDOR_REL" -type f \( -name '*.mk' -o -name '*.sh' -o -name '*.rc' -o -name '*.prop' -o -name '*.bp' \) \
              -not -path '*/.git/*' -exec grep -lU $'\r' {} + 2>/dev/null || true)"
if [ -n "$crlf_files" ]; then
  echo "::warning::CRLF line endings found, converting for this run:"
  echo "$crlf_files"
  while IFS= read -r f; do sed -i 's/\r$//' "$f"; done <<< "$crlf_files"
fi

# ---------------------------------------------------------------- 5. verify product setup
grep -q "${PRODUCT}\.mk" "$DEVICE_REL/AndroidProducts.mk" \
  || fail "$DEVICE_REL/AndroidProducts.mk does not mention ${PRODUCT}.mk"
grep -qE "^PRODUCT_NAME[[:space:]]*:=[[:space:]]*${PRODUCT}[[:space:]]*$" "$DEVICE_REL/${PRODUCT}.mk" \
  || fail "$DEVICE_REL/${PRODUCT}.mk must contain exactly: PRODUCT_NAME := ${PRODUCT}"
grep -q "${PRODUCT}" "$DEVICE_REL/vendorsetup.sh" \
  || fail "$DEVICE_REL/vendorsetup.sh does not add a lunch combo for ${PRODUCT}"

missing=0
for mk in "$DEVICE_REL/${PRODUCT}.mk" "$DEVICE_REL/device_${DEVICE}.mk"; do
  while IFS= read -r p; do
    case "$p" in
      device/*|vendor/*)
        if [ ! -e "$p" ]; then echo "::error::$mk inherits '$p' but it does not exist"; missing=1; fi ;;
    esac
  done < <(sed -nE 's/^[[:space:]]*\$\(call[[:space:]]+inherit-product,[[:space:]]*([^)]*)\).*/\1/p' "$mk")
done
[ "$missing" = 0 ] || exit 1

echo "[prep] AndroidProducts.mk files the build system will find for ${DEVICE}:"
find -L device -maxdepth 6 -name AndroidProducts.mk | grep -i "${DEVICE}" || fail "build-system search (find -L device -maxdepth 6) does not see AndroidProducts.mk"

probe="$(mktemp)"
cat > "$probe" <<'MK'
LOCAL_DIR := $(patsubst %/,%,$(dir $(AP)))
include $(AP)
$(info PRODUCT_MAKEFILES=$(PRODUCT_MAKEFILES))
all:;
MK
result="$(make -s -f "$probe" "AP=$PWD/$DEVICE_REL/AndroidProducts.mk" 2>&1)" || { echo "$result"; fail "AndroidProducts.mk does not parse"; }
rm -f "$probe"
echo "[prep] $result"
mkpath="$(printf '%s\n' "$result" \
  | sed -nE 's#.*PRODUCT_MAKEFILES=[[:space:]]*(.*)#\1#p' \
  | tr ' ' '\n' \
  | sed -E 's/^[[:space:]\\]+//; s/[[:space:]]+$//' \
  | grep -E "/${PRODUCT}\.mk$" \
  | head -n 1 || true)"
[ -n "$mkpath" ] && [ -f "$mkpath" ] || fail "PRODUCT_MAKEFILES does not resolve to an existing ${PRODUCT}.mk"

log "OK: ${PRODUCT} resolves to ${mkpath#"$PWD"/}"
