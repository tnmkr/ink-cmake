# SPDX-License-Identifier: Apache-2.0

add_library(ink_strokes_input STATIC
  internal/stroke_input_validation_helpers.cc
  internal/stroke_input_validation_helpers.h
  stroke_input.cc
  stroke_input.h
  stroke_input_batch.cc
  stroke_input_batch.h
)
add_library(ink::strokes_input ALIAS ink_strokes_input)

target_include_directories(ink_strokes_input PUBLIC
  ${PROJECT_SOURCE_DIR}
)

target_link_libraries(ink_strokes_input
  PUBLIC
    absl::absl_check
    absl::span
    absl::status
    absl::statusor
    absl::strings
    ink::geometry
    ink::types
  PRIVATE
    absl::status_macros
)

if(INK_BUILD_TESTS)
  add_library(ink_strokes_input_type_matchers STATIC
    type_matchers.cc
    type_matchers.h
  )
  add_library(ink::strokes_input_type_matchers ALIAS ink_strokes_input_type_matchers)
  target_link_libraries(ink_strokes_input_type_matchers
    PUBLIC
      absl::span
      GTest::gmock
      ink::geometry_test_matchers
      ink::strokes_input
      ink::types_test_matchers
  )

  add_library(ink_strokes_input_synthetic_test_inputs STATIC
    synthetic_test_inputs.cc
    synthetic_test_inputs.h
  )
  add_library(ink::strokes_input_synthetic_test_inputs ALIAS ink_strokes_input_synthetic_test_inputs)
  target_link_libraries(ink_strokes_input_synthetic_test_inputs
    PUBLIC
      absl::absl_check
      ink::geometry
      ink::strokes_input
      ink::types
  )

  function(ink_add_strokes_input_test target source)
    add_executable(${target} ${source})
    target_link_libraries(${target}
      PRIVATE
        GTest::gmock_main
        ink::strokes_input
        ${ARGN}
    )
    add_test(NAME ${target} COMMAND ${target})
  endfunction()

  # Pure GoogleTest tests (upstream sources unchanged).
  ink_add_strokes_input_test(ink_strokes_input_stroke_input_test stroke_input_test.cc
    absl::hash_testing
    absl::strings
    ink::geometry
    ink::types
  )
  ink_add_strokes_input_test(ink_strokes_input_stroke_input_batch_transform_test stroke_input_batch_transform_test.cc
    absl::status
    absl::status_matchers
    ink::geometry
    ink::strokes_input_type_matchers
    ink::types
  )
  ink_add_strokes_input_test(ink_strokes_input_synthetic_test_inputs_test synthetic_test_inputs_test.cc
    ink::geometry
    ink::geometry_test_matchers
    ink::strokes_input_synthetic_test_inputs
    ink::types
  )
  ink_add_strokes_input_test(ink_strokes_input_internal_stroke_input_validation_helpers_test internal/stroke_input_validation_helpers_test.cc
    absl::status
    absl::status_matchers
    ink::geometry
    ink::types
  )

  # Mixed GoogleTest/FuzzTest files: fork-owned *_cmake_test.cc copies.
  ink_add_strokes_input_test(ink_strokes_input_stroke_input_batch_cmake_test stroke_input_batch_cmake_test.cc
    absl::hash
    absl::hash_testing
    absl::span
    absl::status
    absl::status_matchers
    absl::statusor
    absl::strings
    ink::geometry
    ink::strokes_input_type_matchers
    ink::types
  )
  ink_add_strokes_input_test(ink_strokes_input_stroke_input_batch_iterator_cmake_test stroke_input_batch_iterator_cmake_test.cc
    absl::status
    absl::status_matchers
    ink::geometry
    ink::geometry_test_matchers
    ink::strokes_input_type_matchers
    ink::types
  )
endif()