mkdir -p scripts && cat << 'EOF' > scripts/prep_k10a40.sh
#!/usr/bin/env bash
set -euo pipefail

WORKSPACE_DIR="${1:-${GITHUB_WORKSPACE:-$PWD}}"
DEVICE_CODENAME="${DEVICE:-K10a40}"
BUILD_VARIANT="${BUILD_VARIANT:-userdebug}"

# Locate the synced LineageOS source root (.repo parent directory)
LINEAGE_DIR=""
for candidate in \
  "${LINEAGE_DIR_OVERRIDE:-}" \
  "$WORKSPACE_DIR/lineage" \
  "$WORKSPACE_DIR/../lineage" \
  "/home/runner/lineage" \
  "/home/runner/work/lineage/lineage"
do
  if [ -n "$candidate" ] && [ -d "$candidate/.repo" ]; then
    LINEAGE_DIR="$candidate"
    break
  fi
done

if [ -z "$LINEAGE_DIR" ]; then
  repo_dir="$(find /home/runner -maxdepth 5 -name ".repo" -type d 2>/dev/null | head -n 1 || true)"
  if [ -n "$repo_dir" ]; then
    LINEAGE_DIR="$(dirname "$repo_dir")"
  fi
fi

if [ -z "$LINEAGE_DIR" ] || [ ! -d "$LINEAGE_DIR" ]; then
  echo "::error::Could not locate synced LineageOS directory (workspace: $WORKSPACE_DIR)"
  exit 1
fi

echo "Using LineageOS directory: $LINEAGE_DIR"
cd "$LINEAGE_DIR"

# Copy local manifests into .repo/local_manifests if present in the workspace
if [ -d "$WORKSPACE_DIR/local_manifests" ]; then
  mkdir -p .repo/local_manifests
  cp -f "$WORKSPACE_DIR/local_manifests/"*.xml .repo/local_manifests/ 2>/dev/null || true
elif [ -d "$WORKSPACE_DIR" ] && compgen -G "$WORKSPACE_DIR/*.xml" > /dev/null; then
  mkdir -p .repo/local_manifests
  cp -f "$WORKSPACE_DIR/"*.xml .repo/local_manifests/
fi

echo "Prepared environment for device=$DEVICE_CODENAME variant=$BUILD_VARIANT in $LINEAGE_DIR"
EOF
sed -i 's/\r$//' scripts/prep_k10a40.sh && chmod +x scripts/prep_k10a40.sh && git add scripts/prep_k10a40.sh && git commit -m "Fix variable expansion in prep_k10a40.sh" && git push
