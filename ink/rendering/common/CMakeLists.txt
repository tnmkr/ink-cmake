# SPDX-License-Identifier: Apache-2.0

add_library(ink_rendering_common STATIC
  stroke_attribute_helpers.cc
  stroke_attribute_helpers.h
  tiling_texture_transform.cc
  tiling_texture_transform.h
  wgsl_shader_helpers.cc
  wgsl_shader_helpers.h
)
add_library(ink::rendering_common ALIAS ink_rendering_common)

target_include_directories(ink_rendering_common PUBLIC
  ${PROJECT_SOURCE_DIR}
)

target_link_libraries(ink_rendering_common
  PUBLIC
    absl::core_headers
    absl::nullability
    absl::span
    absl::status
    absl::statusor
    absl::strings
    ink::brush
    ink::color
    ink::geometry
    ink::strokes_internal
  PRIVATE
    absl::absl_check
    absl::absl_log
    absl::overload
)

if(INK_BUILD_TESTS)
  function(ink_add_rendering_common_test target source)
    add_executable(${target} ${source})
    target_link_libraries(${target}
      PRIVATE
        GTest::gmock_main
        ink::rendering_common
        ${ARGN}
    )
    add_test(NAME ${target} COMMAND ${target})
  endfunction()

  ink_add_rendering_common_test(ink_rendering_common_tiling_texture_transform_test tiling_texture_transform_test.cc
    ink::brush
    ink::geometry
    ink::geometry_test_matchers
  )
  ink_add_rendering_common_test(ink_rendering_common_wgsl_shader_helpers_test wgsl_shader_helpers_test.cc
    absl::status_matchers
    absl::statusor
    ink::brush
    ink::color
    ink::geometry
    ink::strokes
    ink::strokes_input
    ink::strokes_internal
    ink::types
  )
endif()