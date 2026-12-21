# SPDX-License-Identifier: Apache-2.0

add_library(ink_rendering_opengl STATIC
  embedded_shaders.h
  gl_functions.cc
  gl_functions.h
  gl_pipeline_resources.cc
  gl_pipeline_resources.h
  opengl_renderer.cc
  opengl_renderer.h
  opengl_texture_store.cc
  opengl_texture_store.h
  scoped_gl_state.cc
  scoped_gl_state.h
  shader_uniforms.cc
  shader_uniforms.h
)
add_library(ink::rendering_opengl ALIAS ink_rendering_opengl)

target_include_directories(ink_rendering_opengl PUBLIC
  ${PROJECT_SOURCE_DIR}
)

target_link_libraries(ink_rendering_opengl
  PUBLIC
    absl::flat_hash_map
    absl::nullability
    absl::span
    absl::status
    absl::statusor
    absl::strings
    absl::time
    ink::brush
    ink::geometry
    ink::rendering_common
    ink::strokes
    ink::strokes_input
    ink::strokes_internal
  PRIVATE
    absl::absl_check
    absl::absl_log
    absl::core_headers
    absl::status_macros
    absl::synchronization
    ink::color
)

if(CMAKE_DL_LIBS)
  target_link_libraries(ink_rendering_opengl PRIVATE ${CMAKE_DL_LIBS})
endif()

if(INK_BUILD_TESTS)
  function(ink_add_rendering_opengl_test target source)
    add_executable(${target} ${source})
    target_link_libraries(${target}
      PRIVATE
        GTest::gmock_main
        ink::rendering_opengl
        ${ARGN}
    )
    add_test(NAME ${target} COMMAND ${target})
  endfunction()

  # Pure GoogleTest tests (upstream sources unchanged).
  ink_add_rendering_opengl_test(ink_rendering_opengl_gl_functions_test gl_functions_test.cc
    absl::status
    absl::status_matchers
    absl::statusor
  )
  ink_add_rendering_opengl_test(ink_rendering_opengl_opengl_texture_store_test opengl_texture_store_test.cc
    absl::strings
  )
  ink_add_rendering_opengl_test(ink_rendering_opengl_shader_uniforms_test shader_uniforms_test.cc
    ink::brush
  )
endif()