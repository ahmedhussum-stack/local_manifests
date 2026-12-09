#!/usr/bin/env bash
set -e

LINEAGE_DIR=""
for candidate in \
  "${1:-}/lineage" \
  "${GITHUB_WORKSPACE:-}/lineage" \
  "$PWD/lineage" \
  "/home/runner/work/local_manifests/local_manifests/lineage"
do
  if [ -n "$candidate" ] && [ -d "$candidate" ]; then
    LINEAGE_DIR="$candidate"
    break
  fi
done

if [ -z "$LINEAGE_DIR" ]; then
  repo_parent="$(find /home/runner/work -maxdepth 4 -name ".repo" -type d 2>/dev/null | head -n 1)"
  if [ -n "$repo_parent" ]; then
    LINEAGE_DIR="$(dirname "$repo_parent")"
  fi
fi

if [ -z "$LINEAGE_DIR" ] || [ ! -d "$LINEAGE_DIR" ]; then
  echo "::error::Could not locate synced lineage directory"
  find /home/runner/work -maxdepth 4 2>/dev/null || true
  exit 1
fi

echo "Using LINEAGE_DIR=$LINEAGE_DIR"
cd "$LINEAGE_DIR"
