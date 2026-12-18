# SPDX-License-Identifier: Apache-2.0

add_library(ink_types STATIC
  duration.cc
  duration.h
  internal/copy_on_write.h
  internal/float.h
  iterator_range.h
  numbers.h
  physical_distance.cc
  physical_distance.h
  small_array.h
)
add_library(ink::types ALIAS ink_types)

target_include_directories(ink_types PUBLIC
  ${PROJECT_SOURCE_DIR}
)

target_link_libraries(ink_types
  PUBLIC
    absl::absl_check
    absl::algorithm_container
    absl::nullability
    absl::span
    absl::strings
    absl::time
)

if(INK_BUILD_TESTS)
  add_library(ink_types_test_matchers STATIC
    type_matchers.cc
    type_matchers.h
  )
  add_library(ink::types_test_matchers ALIAS ink_types_test_matchers)
  target_link_libraries(ink_types_test_matchers
    PUBLIC
      absl::strings
      GTest::gmock
      ink::types
  )

  add_executable(ink_types_iterator_range_test iterator_range_test.cc)
  target_link_libraries(ink_types_iterator_range_test
    PRIVATE
      GTest::gmock_main
      ink::types
  )
  add_test(NAME ink_types_iterator_range_test COMMAND ink_types_iterator_range_test)

  add_executable(ink_types_physical_distance_test physical_distance_test.cc)
  target_link_libraries(ink_types_physical_distance_test
    PRIVATE
      GTest::gmock_main
      absl::hash_testing
      absl::strings
      ink::types
      ink::types_test_matchers
  )
  add_test(NAME ink_types_physical_distance_test COMMAND ink_types_physical_distance_test)

  add_executable(ink_types_small_array_test small_array_test.cc)
  target_link_libraries(ink_types_small_array_test
    PRIVATE
      GTest::gmock_main
      absl::span
      absl::strings
      ink::types
  )
  add_test(NAME ink_types_small_array_test COMMAND ink_types_small_array_test)

  add_executable(ink_types_internal_copy_on_write_test internal/copy_on_write_test.cc)
  target_link_libraries(ink_types_internal_copy_on_write_test
    PRIVATE
      GTest::gmock_main
      absl::hash_testing
      ink::types
  )
  add_test(NAME ink_types_internal_copy_on_write_test COMMAND ink_types_internal_copy_on_write_test)

  add_executable(ink_types_duration_cmake_test duration_cmake_test.cc)
  target_link_libraries(ink_types_duration_cmake_test
    PRIVATE
      GTest::gmock_main
      absl::hash_testing
      absl::strings
      absl::time
      ink::types
      ink::types_test_matchers
  )
  add_test(NAME ink_types_duration_cmake_test COMMAND ink_types_duration_cmake_test)
endif()