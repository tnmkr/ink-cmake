# SPDX-License-Identifier: Apache-2.0

add_library(ink_strokes_internal STATIC
  brush_tip_extruder.cc
  brush_tip_extrusion.cc
  brush_tip_modeler.cc
  brush_tip_modeler_helpers.cc
  brush_tip_shape.cc
  brush_tip_state.cc
  circular_extrusion_helpers.cc
  constrain_brush_tip_extrusion.cc
  easing_implementation.cc
  mesh_attribute_interpolation.cc
  modeled_stroke_input.cc
  mutable_multi_mesh.cc
  noise_generator.cc
  rounded_polygon.cc
  stroke_anti_aliasing.cc
  stroke_input_modeler.cc
  stroke_outline.cc
  stroke_segmentation.cc
  stroke_shape_builder.cc
  stroke_shape_update.cc
  stroke_subtraction.cc
  stroke_vertex.cc
  brush_tip_extruder/derivative_calculator.cc
  brush_tip_extruder/derivative_calculator_helpers.cc
  brush_tip_extruder/directed_partial_outline.cc
  brush_tip_extruder/extruded_vertex.cc
  brush_tip_extruder/find_clockwise_winding_segment.cc
  brush_tip_extruder/geometry.cc
  brush_tip_extruder/mutable_mesh_view.cc
  brush_tip_extruder/simplify.cc
  stroke_input_modeler/passthrough_input_modeler.cc
  stroke_input_modeler/sliding_window_input_modeler.cc
)
add_library(ink::strokes_internal ALIAS ink_strokes_internal)

target_include_directories(ink_strokes_internal PUBLIC
  ${PROJECT_SOURCE_DIR}
)

target_link_libraries(ink_strokes_internal
  PUBLIC
    absl::absl_check
    absl::btree
    absl::core_headers
    absl::flat_hash_map
    absl::inlined_vector
    absl::nullability
    absl::span
    absl::statusor
    ink::brush
    ink::color
    ink::geometry
    ink::strokes_input
    ink::types
  PRIVATE
    absl::absl_log
    absl::algorithm_container
    absl::bits
    absl::cleanup
    absl::flat_hash_set
    absl::overload
    absl::status
    absl::strings
)

if(INK_BUILD_TESTS)
  add_library(ink_strokes_internal_type_matchers STATIC
    type_matchers.cc
    type_matchers.h
  )
  add_library(ink::strokes_internal_type_matchers ALIAS ink_strokes_internal_type_matchers)
  target_link_libraries(ink_strokes_internal_type_matchers
    PUBLIC
      absl::inlined_vector
      absl::strings
      GTest::gmock
      ink::geometry
      ink::geometry_internal_test_matchers
      ink::geometry_test_matchers
      ink::strokes_internal
      ink::types
      ink::types_test_matchers
  )

  function(ink_add_strokes_internal_test target source)
    add_executable(${target} ${source})
    target_link_libraries(${target}
      PRIVATE
        GTest::gmock_main
        ink::strokes_internal
        ${ARGN}
    )
    add_test(NAME ${target} COMMAND ${target})
  endfunction()

  # Pure GoogleTest tests (upstream sources unchanged).
  ink_add_strokes_internal_test(ink_strokes_internal_mutable_multi_mesh_test mutable_multi_mesh_test.cc
    absl::status_matchers
    absl::statusor
    ink::geometry
    ink::geometry_test_matchers
    ink::types
  )
  ink_add_strokes_internal_test(ink_strokes_internal_stroke_shape_update_test stroke_shape_update_test.cc
    ink::geometry
    ink::geometry_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_modeled_stroke_input_test modeled_stroke_input_test.cc
    ink::geometry
    ink::geometry_test_matchers
    ink::strokes_internal_type_matchers
    ink::types
    ink::types_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_modeler_helpers_test brush_tip_modeler_helpers_test.cc
    absl::span
    ink::brush
    ink::geometry
    ink::geometry_test_matchers
    ink::strokes_input
    ink::strokes_internal_type_matchers
    ink::types
    ink::types_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_circular_extrusion_helpers_test circular_extrusion_helpers_test.cc
    ink::geometry
    ink::geometry_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extrusion_test brush_tip_extrusion_test.cc
    ink::geometry
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_test brush_tip_extruder_test.cc
    absl::span
    absl::strings
    ink::geometry
    ink::geometry_test_matchers
    ink::types
  )
  ink_add_strokes_internal_test(ink_strokes_internal_stroke_vertex_test stroke_vertex_test.cc
    absl::status_matchers
    absl::statusor
    ink::geometry
    ink::geometry_test_matchers
    ink::types
  )
  ink_add_strokes_internal_test(ink_strokes_internal_stroke_outline_test stroke_outline_test.cc)
  ink_add_strokes_internal_test(ink_strokes_internal_stroke_shape_builder_test stroke_shape_builder_test.cc
    absl::status
    absl::status_matchers
    absl::statusor
    ink::brush
    ink::geometry
    ink::geometry_test_matchers
    ink::strokes_input
    ink::types
  )
  ink_add_strokes_internal_test(ink_strokes_internal_rounded_polygon_test rounded_polygon_test.cc
    absl::strings
    ink::geometry
    ink::geometry_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_constrain_brush_tip_extrusion_test constrain_brush_tip_extrusion_test.cc
    ink::geometry
    ink::strokes_internal_type_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_mesh_attribute_interpolation_test mesh_attribute_interpolation_test.cc
    absl::status_matchers
    absl::statusor
    ink::geometry
    ink::types
  )
  ink_add_strokes_internal_test(ink_strokes_internal_stroke_anti_aliasing_test stroke_anti_aliasing_test.cc
    absl::absl_check
    absl::flat_hash_map
    absl::statusor
    ink::geometry
    ink::geometry_internal_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_stroke_segmentation_test stroke_segmentation_test.cc
    absl::status_matchers
    absl::statusor
    ink::geometry
    ink::geometry_test_matchers
  )

  # Mixed GoogleTest/FuzzTest files: fork-owned *_cmake_test.cc copies.
  ink_add_strokes_internal_test(ink_strokes_internal_stroke_input_modeler_cmake_test stroke_input_modeler_cmake_test.cc
    absl::absl_check
    absl::status_matchers
    absl::statusor
    ink::brush
    ink::geometry
    ink::geometry_test_matchers
    ink::strokes_input
    ink::strokes_internal_type_matchers
    ink::types
    ink::types_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_state_cmake_test brush_tip_state_cmake_test.cc
    ink::geometry
    ink::geometry_test_matchers
    ink::strokes_internal_type_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_modeler_cmake_test brush_tip_modeler_cmake_test.cc
    ink::brush
    ink::geometry
    ink::geometry_test_matchers
    ink::strokes_input
    ink::strokes_internal_type_matchers
    ink::types
  )
  ink_add_strokes_internal_test(ink_strokes_internal_easing_implementation_cmake_test easing_implementation_cmake_test.cc
    absl::inlined_vector
    ink::brush
  )
  ink_add_strokes_internal_test(ink_strokes_internal_noise_generator_cmake_test noise_generator_cmake_test.cc)
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_shape_cmake_test brush_tip_shape_cmake_test.cc
    absl::span
    absl::strings
    ink::geometry
    ink::geometry_internal_test_matchers
    ink::geometry_test_matchers
  )

    ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_mutable_mesh_view_test
    brush_tip_extruder/mutable_mesh_view_test.cc
    ink::geometry
    ink::geometry_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_derivative_calculator_test
    brush_tip_extruder/derivative_calculator_test.cc
    absl::span
    ink::geometry
    ink::geometry_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_derivative_calculator_helpers_test
    brush_tip_extruder/derivative_calculator_helpers_test.cc
    ink::geometry
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_directed_partial_outline_test
    brush_tip_extruder/directed_partial_outline_test.cc
    ink::geometry
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_extruded_vertex_test
    brush_tip_extruder/extruded_vertex_test.cc
    ink::color_test_matchers
    ink::geometry
    ink::geometry_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_find_clockwise_winding_segment_test
    brush_tip_extruder/find_clockwise_winding_segment_test.cc
    absl::span
    ink::geometry
    ink::geometry_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_geometry_non_position_attributes_test
    brush_tip_extruder/geometry_non_position_attributes_test.cc
    absl::absl_check
    ink::geometry
    ink::geometry_test_matchers
    ink::types
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_geometry_extrusion_break_test
    brush_tip_extruder/geometry_extrusion_break_test.cc
    absl::span
    absl::strings
    ink::geometry
    ink::geometry_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_geometry_save_test
    brush_tip_extruder/geometry_save_test.cc
    absl::nullability
    absl::span
    ink::geometry
    ink::geometry_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_geometry_test
    brush_tip_extruder/geometry_test.cc
    ink::geometry
    ink::geometry_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_geometry_vertex_label_test
    brush_tip_extruder/geometry_vertex_label_test.cc
    ink::geometry
    ink::geometry_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_geometry_mesh_derivatives_test
    brush_tip_extruder/geometry_mesh_derivatives_test.cc
    absl::absl_check
    ink::geometry
    ink::geometry_test_matchers
    ink::types
  )
  ink_add_strokes_internal_test(ink_strokes_internal_brush_tip_extruder_simplify_test
    brush_tip_extruder/simplify_test.cc
    ink::geometry
    ink::geometry_test_matchers
  )
    ink_add_strokes_internal_test(ink_strokes_internal_stroke_input_modeler_passthrough_input_modeler_cmake_test
    stroke_input_modeler/passthrough_input_modeler_cmake_test.cc
    absl::absl_check
    absl::status_matchers
    ink::brush
    ink::geometry
    ink::geometry_test_matchers
    ink::strokes_input
    ink::strokes_internal_type_matchers
    ink::types
    ink::types_test_matchers
  )
  ink_add_strokes_internal_test(ink_strokes_internal_stroke_input_modeler_sliding_window_input_modeler_cmake_test
    stroke_input_modeler/sliding_window_input_modeler_cmake_test.cc
    absl::span
    absl::status_matchers
    absl::statusor
    ink::brush
    ink::geometry
    ink::geometry_test_matchers
    ink::strokes_input
    ink::strokes_internal_type_matchers
    ink::types
  )
endif()