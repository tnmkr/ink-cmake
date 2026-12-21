# SPDX-License-Identifier: Apache-2.0

add_library(ink_strokes STATIC
  in_progress_stroke.cc
  in_progress_stroke.h
  stroke.cc
  stroke.h
  stroke_paint_animation_clock.cc
  stroke_paint_animation_clock.h
)
add_library(ink::strokes ALIAS ink_strokes)

target_include_directories(ink_strokes PUBLIC
  ${PROJECT_SOURCE_DIR}
)

target_link_libraries(ink_strokes
  PUBLIC
    absl::absl_check
    absl::inlined_vector
    absl::nullability
    absl::span
    absl::status
    absl::time
    ink::brush
    ink::color
    ink::geometry
    ink::strokes_input
    ink::strokes_internal
    ink::types
  PRIVATE
    absl::algorithm_container
    absl::absl_log
    absl::flat_hash_set
    absl::status_macros
    absl::statusor
    absl::str_format
)

if(INK_BUILD_TESTS)
  function(ink_add_strokes_test target source)
    add_executable(${target} ${source})
    target_link_libraries(${target}
      PRIVATE
        GTest::gmock_main
        ink::strokes
        ${ARGN}
    )
    add_test(NAME ${target} COMMAND ${target})
  endfunction()

  # Pure GoogleTest tests (upstream sources unchanged).
  ink_add_strokes_test(ink_strokes_in_progress_stroke_test in_progress_stroke_test.cc
    absl::absl_check
    absl::span
    absl::status
    absl::status_matchers
    absl::statusor
    absl::string_view
    ink::brush
    ink::brush_type_matchers
    ink::color
    ink::geometry
    ink::geometry_test_matchers
    ink::strokes_input
    ink::strokes_input_type_matchers
    ink::types
  )
  ink_add_strokes_test(ink_strokes_stroke_paint_animation_clock_test stroke_paint_animation_clock_test.cc
    absl::status_matchers
    absl::statusor
    absl::time
    ink::brush
    ink::types
  )

  # Mixed GoogleTest/FuzzTest file: fork-owned copy.
  ink_add_strokes_test(ink_strokes_stroke_cmake_test stroke_cmake_test.cc
    absl::absl_check
    absl::span
    absl::status
    absl::status_matchers
    absl::statusor
    absl::strings
    absl::string_view
    ink::brush
    ink::brush_type_matchers
    ink::color
    ink::geometry
    ink::geometry_mesh_test_helpers
    ink::geometry_test_matchers
    ink::strokes_input
    ink::strokes_input_type_matchers
    ink::types
  )
endif()
