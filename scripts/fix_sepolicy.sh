#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="${1:-$PWD}"
cd "$ROOT_DIR"

echo "Scanning device/ and vendor/ for SELinux neverallow violations..."

python3 - <<'PY'
import os
import re

search_roots = ["device", "vendor"]

rule_patterns = [
    re.compile(r"^\s*allow\s+\S*system_server\S*\s+dalvikcache_data_file\s*:\s*file\b"),
    re.compile(r"^\s*allow\s+\S*init\S*\s+device\s*:\s*chr_file\b"),
    re.compile(r"^\s*allow\s+\S*fsck\S*\s+block_device\s*:\s*blk_file\b"),
]

patched_files = 0
commented_lines = 0

for base in search_roots:
    if not os.path.isdir(base):
        continue
    for dirpath, _, filenames in os.walk(base):
        for fname in filenames:
            if not fname.endswith(".te"):
                continue
            fpath = os.path.join(dirpath, fname)
            with open(fpath, "r", encoding="utf-8", errors="replace") as f:
                lines = f.readlines()

            modified = False
            out_lines = []
            for line in lines:
                stripped = line.lstrip()
                if not stripped.startswith("#") and any(p.search(line) for p in rule_patterns):
                    indent = line[: len(line) - len(stripped)]
                    out_lines.append(f"{indent}# [patched for Android 8.1 neverallow] {stripped}")
                    modified = True
                    commented_lines += 1
                else:
                    out_lines.append(line)

            if modified:
                with open(fpath, "w", encoding="utf-8", newline="\n") as f:
                    f.writelines(out_lines)
                patched_files += 1
                print(f"Patched: {fpath}")

print(f"Summary: {commented_lines} line(s) commented across {patched_files} .te file(s).")
PY

echo "Cleaning stale sepolicy intermediates for K10a40..."
rm -rf \
  out/target/product/K10a40/obj/ETC/sepolicy* \
  out/target/product/K10a40/obj/RECOVERY_RAMDISK/root/sepolicy \
  out/target/product/K10a40/recovery/root/sepolicy

echo "Done. Ready to run lunch and mka bacon."
