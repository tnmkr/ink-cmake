# SPDX-License-Identifier: Apache-2.0

cmake_minimum_required(VERSION 3.28)

project(ink VERSION 1.1.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

option(INK_BUILD_TESTS "Build Ink tests" ${PROJECT_IS_TOP_LEVEL})

include(FetchContent)

if (INK_BUILD_TESTS)
  enable_testing()

  set(BUILD_GMOCK ON CACHE BOOL "Build GoogleMock for Ink tests" FORCE)
  set(INSTALL_GTEST OFF CACHE BOOL "Disable GoogleTest install rules" FORCE)
  set(gtest_force_shared_crt ON CACHE BOOL "User shared CRT for GoogleTest on MSVC" FORCE)

  FetchContent_Declare(
    googletest
    GIT_REPOSITORY https://github.com/google/googletest.git
    GIT_TAG v1.17.0
    GIT_SHALLOW TRUE
    SYSTEM
    EXCLUDE_FROM_ALL
  )
  FetchContent_MakeAvailable(googletest)

  # GoogleTest 1.17 compiled as C++20 triggers clang 22's new
  # -Wcharacter-conversion warning, which GoogleTest's own -Werror turns into
  # an error. Compile only GoogleTest/GoogleMock at their C++17 baseline; Ink
  # targets remain C++20.
  foreach(gtest_target IN ITEMS gtest gtest_main gmock gmock_main)
    if(TARGET ${gtest_target})
      set_target_properties(${gtest_target} PROPERTIES
        CXX_STANDARD 17
        CXX_STANDARD_REQUIRED ON
      )
    endif()
  endforeach()
endif()

set(ABSL_BUILD_TESTING OFF CACHE BOOL "Build Abseil's own tests" FORCE)
set(ABSL_BUILD_TEST_HELPERS ${INK_BUILD_TESTS} CACHE BOOL "Build Abseil test helper libraries" FORCE)
set(ABSL_USE_EXTERNAL_GOOGLETEST ON CACHE BOOL "Use GoogleTest targets provided by this project" FORCE)
set(ABSL_FIND_GOOGLETEST OFF CACHE BOOL "Do not search for an installed GoogleTest" FORCE)
set(ABSL_ENABLE_INSTALL OFF CACHE BOOL "Enable Abseil install rules" FORCE)
set(ABSL_PROPAGATE_CXX_STD ON CACHE BOOL "Propagate Abseil's C++ standard requirement" FORCE)

FetchContent_Declare(
  absl
  GIT_REPOSITORY https://github.com/abseil/abseil-cpp.git
  GIT_TAG 20260526.0
  GIT_SHALLOW TRUE
  SYSTEM
  EXCLUDE_FROM_ALL
)
FetchContent_MakeAvailable(absl)

FetchContent_Declare(
  libtess2
  GIT_REPOSITORY https://github.com/memononen/libtess2.git
  GIT_TAG 446bae6dfb4c3efb43cb2764379574dcb4f0ee6c
)
FetchContent_MakeAvailable(libtess2)

# MSVC and clang-cl report __cplusplus as 199711L unless /Zc:__cplusplus is
# passed. Ink's headers use __cplusplus to select C++20 standard-library
# facilities.
if(MSVC OR (CMAKE_CXX_COMPILER_ID STREQUAL "Clang" AND
            CMAKE_CXX_COMPILER_FRONTEND_VARIANT STREQUAL "MSVC"))
  add_compile_options("$<$<COMPILE_LANGUAGE:CXX>:/Zc:__cplusplus>")
endif()

add_subdirectory(cmake/libtess2)
add_subdirectory(ink/types)
add_subdirectory(ink/color)
add_subdirectory(ink/geometry)
add_subdirectory(ink/strokes/input)
add_subdirectory(ink/brush)
add_subdirectory(ink/strokes/internal)
add_subdirectory(ink/strokes)
add_subdirectory(ink/rendering/common)
add_subdirectory(ink/rendering/opengl)

if(INK_BUILD_TESTS)
  add_executable(ink_cmake_smoke_test tests/smoke_test.cc)
  target_link_libraries(ink_cmake_smoke_test PRIVATE absl::strings)
  add_test(NAME ink_cmake_smoke_test COMMAND ink_cmake_smoke_test)
endif()