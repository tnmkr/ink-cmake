# SPDX-License-Identifier: Apache-2.0

add_library(ink_strokes_input STATIC
  stroke_input.cc
  stroke_input.h
)
add_library(ink::strokes_input ALIAS ink_strokes_input)

target_include_directories(ink_strokes_input 
  PUBLIC
    ${PROJECT_SOURCE_DIR}
)

target_link_libraries(ink_strokes_input
  PUBLIC
    absl::absl_check
    absl::strings
    ink::geometry
    ink::types
)