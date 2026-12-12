#!/usr/bin/env bash
set -euo pipefail

cd "${1:-$PWD}"

[ -d device/lenovo/K10a40/sepolicy ] || { echo "ERROR: device sepolicy not found"; exit 1; }

# Only the K10a40 trees are touched; upstream sepolicy stays as it is.
python3 - <<'PY'
import os, re

roots = ["device/lenovo/K10a40", "vendor/lenovo/K10a40"]
rules = [re.compile(p) for p in (
    r"^\s*allow\s+system_server\s+dalvikcache_data_file\s*:\s*file\b[^;]*;",
    r"^\s*allow\s+init\s+device\s*:\s*chr_file\b[^;]*;",
    r"^\s*allow\s+fsck\s+block_device\s*:\s*blk_file\b[^;]*;",
)]

count = 0
for root in roots:
    for dirpath, _, names in os.walk(root):
        for name in names:
            if not name.endswith(".te"):
                continue
            path = os.path.join(dirpath, name)
            with open(path, encoding="utf-8", errors="replace") as f:
                lines = f.readlines()
            out = [("# [neverallow] " + l) if any(r.search(l) for r in rules) else l for l in lines]
            if out != lines:
                changed = sum(a != b for a, b in zip(lines, out))
                count += changed
                with open(path, "w", encoding="utf-8", newline="\n") as f:
                    f.writelines(out)
                print(f"Patched {changed} rule(s): {path}")
print(f"Total rules commented: {count}")
PY

rm -rf out/target/product/K10a40/obj/ETC/sepolicy*
