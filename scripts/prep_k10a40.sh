LINEAGE_ROOT="${1:-/home/runner/android/lineage}"

for inc_dir in \
  "$LINEAGE_ROOT/device/lenovo/K10a40/libgralloc_extra/include"
)
do
  mkdir -p "$inc_dir/ui"
  # Symlink or move files so that they are visible in include/ui
  if [ -f "$inc_dir/GraphicBufferExtra.h" ]; then
    mv "$inc_dir/GraphicBufferExtra.h" "$inc_dir/ui/GraphicBufferExtra.h"
  fi

  if [ ! -f "$inc_dir/ui/GraphicBufferExtra.h" ]; then
    found_gbe="$(find "$LINEAGE_ROOT/device" "$LINEAGE_ROOT/vendor" "$LINEAGE_ROOT/frameworks/native" -name "GraphicBufferExtra.h" 2>/dev/null | head -n 1)"
    if [ -n "$found_gbe" ]; then
      cp -f "$found_gbe" "$inc_dir/ui/GraphicBufferExtra.h"
    else
      cat > "$inc_dir/ui/GraphicBufferExtra.h" <<'EOF'
#pragma once
#include <cstdint>
#include <system/window.h>

namespace android {
enum {
    GRALLOC_EXTRA_GET_IOCTL_ION_FD = 1,
    GRALLOC_EXTRA_GET_ALLOC_INFO = 2,
    GRALLOC_EXTRA_GET_WIDTH = 3,
    GRALLOC_EXTRA_GET_HEIGHT = 4,
    GRALLOC_EXTRA_GET_FORMAT = 5,
    GRALLOC_EXTRA_GET_USAGE = 6,
    GRALLOC_EXTRA_GET_BYTE_STRIDE = 7,
    GRALLOC_EXTRA_GET_VERTICAL_STRIDE = 8,
    GRALLOC_EXTRA_GET_BUFFER_INFO = 9,
    GRALLOC_EXTRA_GET_MVAL = 10,
    GRALLOC_EXTRA_SET_IOCTL_ION_FD = 101,
    GRALLOC_EXTRA_SET_ALLOC_INFO = 102,
    GRALLOC_EXTRA_SET_BUFFER_INFO = 103,
    GRALLOC_EXTRA_SET_MVAL = 104,
    GRALLOC_EXTRA_MASK_IOCTL_ION_FD = 1 << 0,
    GRALLOC_EXTRA_MASK_ALLOC_INFO = 1 << 1,
    GRALLOC_EXTRA_MASK_WIDTH = 1 << 2,
    GRALLOC_EXTRA_MASK_HEIGHT = 1 << 3,
    GRALLOC_EXTRA_MASK_FORMAT = 1 << 4,
    GRALLOC_EXTRA_MASK_USAGE = 1 << 5,
    GRALLOC_EXTRA_MASK_BYTE_STRIDE = 1 << 6,
    GRALLOC_EXTRA_MASK_VERTICAL_STRIDE = 1 << 7,
    GRALLOC_EXTRA_MASK_BUFFER_INFO = 1 << 8,
    GRALLOC_EXTRA_MASK_MVAL = 1 << 9,
    GRALLOC_EXTRA_OK = 0,
    GRALLOC_EXTRA_INVAL = -1,
};

typedef struct gralloc_extra_ion_sf_info_t {
    int ion_fd;
    unsigned int width;
    unsigned int height;
    int format;
    unsigned int usage;
    unsigned int byte_stride;
    unsigned int vertical_stride;
    unsigned int status;
    unsigned int pool_id;
    unsigned int yuv_info;
    unsigned int buffer_type;
    unsigned int video_param;
    unsigned int smvr_info;
} gralloc_extra_ion_sf_info_t;

extern "C" int gralloc_extra_query(buffer_handle_t handle, unsigned int cmd, void* data);
extern "C" int gralloc_extra_perform(buffer_handle_t handle, unsigned int cmd, void* data);
extern "C" int gralloc_extra_sf_get_status(buffer_handle_t handle, unsigned int* status);
extern "C" int gralloc_extra_sf_set_status(buffer_handle_t handle, unsigned int mask, unsigned int value);
}
EOF
    fi
  fi

  if [ ! -f "$inc_dir/graphics_mtk_defs.h" ]; then
    found_mtk="$(find "$LINEAGE_ROOT/device" "$LINEAGE_ROOT/vendor" "$LINEAGE_ROOT/frameworks/native" -name "graphics_mtk_defs.h" 2>/dev/null | head -n 1)"
    if [ -n "$found_mtk" ]; then
      cp -f "$found_mtk" "$inc_dir/graphics_mtk_defs.h"
    else
      cat > "$inc_dir/graphics_mtk_defs.h" <<'EOF'
#pragma once
#include <cstdint>

enum {
    MTK_GRALLOC_PRODUCER_UNKNOWN = 0,
    MTK_GRALLOC_PRODUCER_GPU = 1,
    MTK_GRALLOC_PRODUCER_HWC = 2,
    MTK_GRALLOC_PRODUCER_CAMERA = 3,
    MTK_GRALLOC_PRODUCER_VDEC = 4,
    MTK_GRALLOC_PRODUCER_VENC = 5,
    MTK_GRALLOC_PRODUCER_MDP = 6,
};

enum {
    MTK_PIXEL_FORMAT_YV12 = 0x32315659,
    MTK_PIXEL_FORMAT_NV12 = 0x3231564E,
    MTK_PIXEL_FORMAT_I420 = 0x30323449,
};
EOF
    fi
  fi
done
