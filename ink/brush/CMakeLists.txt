# SPDX-License-Identifier: Apache-2.0

add_library(ink_brush STATIC
  brush.cc
  brush.h
  brush_behavior.cc
  brush_behavior.h
  brush_coat.cc
  brush_coat.h
  brush_family.cc
  brush_family.h
  brush_paint.cc
  brush_paint.h
  brush_tip.cc
  brush_tip.h
  color_function.cc
  color_function.h
  easing_function.cc
  easing_function.h
  internal/brush_family_internal_accessor.h
  stock_brushes.cc
  stock_brushes.h
  version.h
)
add_library(ink::brush ALIAS ink_brush)

target_include_directories(ink_brush PUBLIC
  ${PROJECT_SOURCE_DIR}
)

target_link_libraries(ink_brush
  PUBLIC
    absl::absl_check
    absl::flat_hash_set
    absl::inlined_vector
    absl::span
    absl::status
    absl::statusor
    absl::strings
    absl::time
    ink::color
    ink::geometry
    ink::types
  PRIVATE
    absl::algorithm_container
    absl::overload
    absl::status_macros
    absl::str_format
    absl::string_view
    ink::strokes_input
)

if(INK_BUILD_TESTS)
  add_library(ink_brush_type_matchers STATIC
    type_matchers.cc
    type_matchers.h
  )
  add_library(ink::brush_type_matchers ALIAS ink_brush_type_matchers)
  target_link_libraries(ink_brush_type_matchers
    PUBLIC
      absl::overload
      absl::strings
      GTest::gmock
      ink::brush
      ink::geometry_test_matchers
      ink::types_test_matchers
  )

  add_library(ink_brush_stock_brushes_test_params STATIC
    stock_brushes_test_params.cc
    stock_brushes_test_params.h
  )
  add_library(ink::brush_stock_brushes_test_params ALIAS ink_brush_stock_brushes_test_params)
  target_link_libraries(ink_brush_stock_brushes_test_params
    PUBLIC
      ink::brush
  )

  function(ink_add_brush_test target source)
    add_executable(${target} ${source})
    target_link_libraries(${target}
      PRIVATE
        GTest::gmock_main
        ink::brush
        ${ARGN}
    )
    add_test(NAME ${target} COMMAND ${target})
  endfunction()

  # Pure GoogleTest tests (upstream sources unchanged).
  ink_add_brush_test(ink_brush_brush_test brush_test.cc
    absl::absl_check
    absl::hash_testing
    absl::status
    absl::status_matchers
    absl::statusor
    absl::strings
    ink::brush_type_matchers
    ink::color
    ink::geometry
  )
  ink_add_brush_test(ink_brush_brush_tip_test brush_tip_test.cc
    absl::strings
    ink::geometry
    ink::types
  )
  ink_add_brush_test(ink_brush_stock_brushes_test stock_brushes_test.cc
    absl::flat_hash_set
    ink::brush_stock_brushes_test_params
  )

  # Mixed GoogleTest/FuzzTest files: fork-owned *_cmake_test.cc copies.
  ink_add_brush_test(ink_brush_brush_behavior_cmake_test brush_behavior_cmake_test.cc
    absl::status
    absl::status_matchers
    absl::strings
  )
  ink_add_brush_test(ink_brush_brush_coat_cmake_test brush_coat_cmake_test.cc
    absl::flat_hash_set
    absl::hash_testing
    absl::status
    absl::status_matchers
    absl::statusor
    absl::strings
    ink::geometry
  )
  ink_add_brush_test(ink_brush_brush_family_cmake_test brush_family_cmake_test.cc
    absl::hash_testing
    absl::span
    absl::status
    absl::status_matchers
    absl::statusor
    absl::strings
    absl::time
    ink::brush_type_matchers
    ink::geometry
    ink::types
  )
  ink_add_brush_test(ink_brush_brush_paint_cmake_test brush_paint_cmake_test.cc
    absl::hash_testing
    absl::status
    absl::status_matchers
    absl::statusor
    absl::strings
    absl::time
    ink::color
    ink::geometry
  )
  ink_add_brush_test(ink_brush_color_function_cmake_test color_function_cmake_test.cc
    absl::hash_testing
    absl::status
    absl::status_matchers
    absl::strings
    ink::color
    ink::color_test_matchers
    ink::geometry
  )
  ink_add_brush_test(ink_brush_easing_function_cmake_test easing_function_cmake_test.cc
    absl::status
    absl::status_matchers
    absl::strings
  )
endif()