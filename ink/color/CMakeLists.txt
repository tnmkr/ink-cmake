# SPDX-License-Identifier: Apache-2.0

add_library(ink_color STATIC
  color.cc
  color.h
  color_space.cc
  color_space.h
)
add_library(ink::color ALIAS ink_color)

target_include_directories(ink_color
  PUBLIC
    ${PROJECT_SOURCE_DIR}
)

target_link_libraries(ink_color
  PUBLIC
    absl::absl_check
    absl::absl_log
    absl::str_format
)

if(INK_BUILD_TESTS)
  add_library(ink_color_test_matchers STATIC
    type_matchers.cc
    type_matchers.h
  )
  add_library(ink::color_test_matchers ALIAS ink_color_test_matchers)

  target_link_libraries(ink_color_test_matchers
    PUBLIC
      absl::str_format
      absl::strings
      GTest::gmock
      ink::color
  )

  add_executable(ink_color_color_space_cmake_test color_space_cmake_test.cc)
  target_link_libraries(ink_color_color_space_cmake_test PRIVATE
    GTest::gmock_main
    absl::strings
    ink::color
    ink::color_test_matchers
  )
  add_test(NAME ink_color_color_space_cmake_test COMMAND ink_color_color_space_cmake_test)

  add_executable(ink_color_color_cmake_test color_cmake_test.cc)
  target_link_libraries(ink_color_color_cmake_test PRIVATE
    GTest::gmock_main
    absl::hash_testing
    absl::str_format
    absl::strings
    ink::color
    ink::color_test_matchers
  )
  add_test(NAME ink_color_color_cmake_test COMMAND ink_color_color_cmake_test)
endif()