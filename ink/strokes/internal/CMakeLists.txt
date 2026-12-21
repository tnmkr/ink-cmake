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