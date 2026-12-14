[  8% 6269/73631] Export includes file:  -- /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libfilterpack_imageproc_intermediates/export_includes
[  8% 6270/73631] Import includes file: /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libfilterpack_imageproc_intermediates/import_includes
[  8% 6271/73631] Export includes file:  -- /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libfmjni_intermediates/export_includes
[  8% 6272/73631] Check module type: /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libfilterfw_intermediates/link_type
[  8% 6273/73631] target thumb C: libfilterpack_imageproc <= frameworks/base/media/mca/filterpacks/native/imageproc/brightness.c
[  8% 6274/73631] target thumb C: libfilterpack_imageproc <= frameworks/base/media/mca/filterpacks/native/imageproc/invert.c
[  8% 6275/73631] target thumb C: libfilterpack_imageproc <= frameworks/base/media/mca/filterpacks/native/imageproc/contrast.c
[  8% 6276/73631] Check module type: /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libfilterpack_imageproc_intermediates/link_type
[  8% 6277/73631] Check module type: /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libfmjni_intermediates/link_type
[  8% 6278/73631] Export includes file:  -- /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libion_intermediates/export_includes
[  8% 6279/73631] Export includes file:  -- /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libged_intermediates/export_includes
[  8% 6280/73631] target thumb C: libfilterpack_imageproc <= frameworks/base/media/mca/filterpacks/native/imageproc/to_rgba.c
[  8% 6281/73631] target Prebuilt: libged (/home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libged_intermediates/LINKED/libged.so)
[  8% 6282/73631] target Unpacked: libged (/home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libged_intermediates/PACKED/libged.so)
[  8% 6283/73631] Check module type: /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libion_intermediates/link_type
[  8% 6284/73631] Import includes file: /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libgralloc_extra_intermediates/import_includes
[  8% 6285/73631] target Symbolic: libged (/home/runner/android/lineage/out/target/product/K10a40/symbols/system/vendor/lib/libged.so)
[  8% 6286/73631] Check module type: /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libged_intermediates/link_type
[  8% 6287/73631] target Strip: libged (/home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libged_intermediates/libged.so)
[  8% 6288/73631] build /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libged_intermediates/libged.so.toc
[  8% 6289/73631] Copy: /home/runner/android/lineage/out/target/product/K10a40/obj/lib/libged.so
[  8% 6290/73631] target thumb C++: libgralloc_extra <= device/lenovo/K10a40/libgralloc_extra/GraphicBufferExtra.cpp
FAILED: /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libgralloc_extra_intermediates/GraphicBufferExtra.o 
/bin/bash -c "***  prebuilts/clang/host/linux-x86/clang-4053586/bin/clang++ 	-I device/lenovo/K10a40/include -I device/lenovo/p1m/libgralloc_extra/include -I device/lenovo/p1m/libgralloc_extra/../include -I system/core/libion/include -I frameworks/native/libs/nativewindow/include -I frameworks/native/libs/nativebase/include -I frameworks/native/libs/arect/include -I device/lenovo/K10a40/libgralloc_extra -I /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libgralloc_extra_intermediates -I /home/runner/android/lineage/out/target/product/K10a40/gen/SHARED_LIBRARIES/libgralloc_extra_intermediates -I libnativehelper/include_deprecated \$(cat /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libgralloc_extra_intermediates/import_includes)  -I system/core/include -I system/media/audio/include -I hardware/libhardware/include -I hardware/libhardware_legacy/include -I hardware/ril/include -I libnativehelper/include -I frameworks/native/include -I frameworks/native/op
device/lenovo/K10a40/libgralloc_extra/GraphicBufferExtra.cpp:4:10: fatal error: 'ui/GraphicBufferExtra.h' file not found
#include <ui/GraphicBufferExtra.h>
         ^~~~~~~~~~~~~~~~~~~~~~~~~
1 error generated.
[  8% 6291/73631] Copy: /home/runner/android/lineage/out/target/product/K10a40/obj/lib/libged.so.toc
[  8% 6292/73631] target thumb C++: libgralloc_extra <= device/lenovo/K10a40/libgralloc_extra/GraphicBufferExtra_hal.cpp
FAILED: /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libgralloc_extra_intermediates/GraphicBufferExtra_hal.o 
/bin/bash -c "***  prebuilts/clang/host/linux-x86/clang-4053586/bin/clang++ 	-I device/lenovo/K10a40/include -I device/lenovo/p1m/libgralloc_extra/include -I device/lenovo/p1m/libgralloc_extra/../include -I system/core/libion/include -I frameworks/native/libs/nativewindow/include -I frameworks/native/libs/nativebase/include -I frameworks/native/libs/arect/include -I device/lenovo/K10a40/libgralloc_extra -I /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libgralloc_extra_intermediates -I /home/runner/android/lineage/out/target/product/K10a40/gen/SHARED_LIBRARIES/libgralloc_extra_intermediates -I libnativehelper/include_deprecated \$(cat /home/runner/android/lineage/out/target/product/K10a40/obj/SHARED_LIBRARIES/libgralloc_extra_intermediates/import_includes)  -I system/core/include -I system/media/audio/include -I hardware/libhardware/include -I hardware/libhardware_legacy/include -I hardware/ril/include -I libnativehelper/include -I frameworks/native/include -I frameworks/native/op
device/lenovo/K10a40/libgralloc_extra/GraphicBufferExtra_hal.cpp:13:10: fatal error: 'graphics_mtk_defs.h' file not found
#include <graphics_mtk_defs.h>
         ^~~~~~~~~~~~~~~~~~~~~
1 error generated.
[  8% 6293/73631] target arm C: lib7z <= external/p7zip/C/HuffEnc.c
ninja: build stopped: subcommand failed.
17:23:30 ninja failed with: exit status 1
#### failed to build some targets (04:56 (mm:ss)) ####
Error: Process completed with exit code 1.
