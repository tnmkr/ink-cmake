# SPDX-License-Identifier: Apache-2.0

add_library(ink_libtess2 STATIC
  "${libtess2_SOURCE_DIR}/Source/bucketalloc.c"
  "${libtess2_SOURCE_DIR}/Source/bucketalloc.h"
  "${libtess2_SOURCE_DIR}/Source/dict.c"
  "${libtess2_SOURCE_DIR}/Source/dict.h"
  "${libtess2_SOURCE_DIR}/Source/geom.c"
  "${libtess2_SOURCE_DIR}/Source/geom.h"
  "${libtess2_SOURCE_DIR}/Source/mesh.c"
  "${libtess2_SOURCE_DIR}/Source/mesh.h"
  "${libtess2_SOURCE_DIR}/Source/priorityq.c"
  "${libtess2_SOURCE_DIR}/Source/priorityq.h"
  "${libtess2_SOURCE_DIR}/Source/sweep.c"
  "${libtess2_SOURCE_DIR}/Source/sweep.h"
  "${libtess2_SOURCE_DIR}/Source/tess.c"
  "${libtess2_SOURCE_DIR}/Source/tess.h"
)
add_library(ink::libtess2 ALIAS ink_libtess2)

target_include_directories(ink_libtess2 PUBLIC
  "${libtess2_SOURCE_DIR}/Include"
  "${CMAKE_CURRENT_SOURCE_DIR}/include"
)