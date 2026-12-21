# SPDX-License-Identifier: Apache-2.0

add_library(ink_geometry STATIC
  affine_transform.cc
  affine_transform.h
  angle.cc
  angle.h
  convex_hull.cc
  convex_hull.h
  distance.cc
  distance.h
  envelope.cc
  envelope.h
  intersects.cc
  intersects.h
  mesh.cc
  mesh.h
  mesh_format.cc
  mesh_format.h
  mesh_index_types.h
  mesh_packing_types.cc
  mesh_packing_types.h
  mutable_mesh.cc
  mutable_mesh.h
  partitioned_mesh.cc
  partitioned_mesh.h
  point.cc
  point.h
  quad.cc
  quad.h
  rect.cc
  rect.h
  segment.cc
  segment.h
  tessellator.cc
  tessellator.h
  triangle.cc
  triangle.h
  vec.cc
  vec.h
  internal/algorithms.cc
  internal/algorithms.h
  internal/circle.cc
  internal/circle.h
  internal/convex_hull_helper.h
  internal/generic_tessellator.h
  internal/intersects_internal.cc
  internal/intersects_internal.h
  internal/legacy_segment_intersection.cc
  internal/legacy_segment_intersection.h
  internal/legacy_triangle_contains.cc
  internal/legacy_triangle_contains.h
  internal/legacy_vector_utils.cc
  internal/legacy_vector_utils.h
  internal/lerp.cc
  internal/lerp.h
  internal/mesh_constants.h
  internal/mesh_packing.cc
  internal/mesh_packing.h
  internal/modulo.cc
  internal/modulo.h
  internal/outline_processing.cc
  internal/outline_processing.h
  internal/outline_triangulation.cc
  internal/outline_triangulation.h
  internal/point_tessellation_helper.h
  internal/polyline_processing.cc
  internal/polyline_processing.h
  internal/predicates.cc
  internal/predicates.h
  internal/static_rtree.cc
  internal/static_rtree.h
)
add_library(ink::geometry ALIAS ink_geometry)

target_include_directories(ink_geometry
  PUBLIC
    ${PROJECT_SOURCE_DIR}
)

target_link_libraries(ink_geometry
  PUBLIC
    absl::absl_check
    absl::algorithm_container
    absl::core_headers
    absl::flat_hash_map
    absl::function_ref
    absl::inlined_vector
    absl::nullability
    absl::span
    absl::status
    absl::statusor
    absl::strings
    absl::synchronization
    ink::color
    ink::libtess2
    ink::types
  PRIVATE
    absl::absl_log
    absl::flat_hash_set
    absl::status_macros
    absl::str_format
)

if(INK_BUILD_TESTS)
  add_library(ink_geometry_mesh_test_helpers STATIC
    mesh_test_helpers_cmake.cc
  )
  add_library(ink::geometry_mesh_test_helpers ALIAS ink_geometry_mesh_test_helpers)
  target_link_libraries(ink_geometry_mesh_test_helpers
    PUBLIC
      absl::absl_check
      absl::statusor
      ink::geometry
  )

  add_library(ink_geometry_test_matchers STATIC
    type_matchers.cc
    type_matchers.h
  )
  add_library(ink::geometry_test_matchers ALIAS ink_geometry_test_matchers)
  target_link_libraries(ink_geometry_test_matchers
    PUBLIC
      absl::strings
      GTest::gmock
      ink::geometry
  )

  add_library(ink_geometry_internal_test_matchers STATIC
    internal/test_matchers.cc
    internal/test_matchers.h
  )
  add_library(ink::geometry_internal_test_matchers ALIAS ink_geometry_internal_test_matchers)
  target_link_libraries(ink_geometry_internal_test_matchers
    PUBLIC
      absl::strings
      GTest::gmock
      ink::geometry
      ink::geometry_test_matchers
  )

  function(ink_add_geometry_test target source)
    add_executable(${target} ${source})
    target_link_libraries(${target} PRIVATE
        GTest::gmock_main
        ink::geometry
        ${ARGN}
    )
    add_test(NAME ${target} COMMAND ${target})
  endfunction()

  # Pure GoogleTest tests (upstream sources unchanged).
  ink_add_geometry_test(ink_geometry_distance_test distance_test.cc)
  ink_add_geometry_test(ink_geometry_envelope_test envelope_test.cc
    absl::strings
    ink::geometry_test_matchers
  )
  ink_add_geometry_test(ink_geometry_mesh_packing_types_test mesh_packing_types_test.cc
    absl::strings
  )
  ink_add_geometry_test(ink_geometry_point_test point_test.cc
    absl::hash_testing
    absl::strings
    ink::geometry_test_matchers
  )
  ink_add_geometry_test(ink_geometry_quad_test quad_test.cc
    ink::geometry_test_matchers
  )
  ink_add_geometry_test(ink_geometry_tessellator_test tessellator_test.cc
    absl::status
    absl::status_matchers
    absl::statusor
    ink::geometry_test_matchers
  )

  # Public mixed GoogleTest/FuzzTest files: fork-owned *_cmake_test.cc copies.
  ink_add_geometry_test(ink_geometry_affine_transform_cmake_test affine_transform_cmake_test.cc
    absl::strings
    ink::geometry_test_matchers
  )
  ink_add_geometry_test(ink_geometry_angle_cmake_test angle_cmake_test.cc
    absl::hash_testing
    absl::strings
    ink::geometry_test_matchers
    ink::types
  )
  ink_add_geometry_test(ink_geometry_convex_hull_cmake_test convex_hull_cmake_test.cc)
  ink_add_geometry_test(ink_geometry_mesh_format_cmake_test mesh_format_cmake_test.cc
    absl::hash_testing
    absl::span
    absl::status
    absl::status_matchers
    absl::statusor
    absl::strings
  )
  ink_add_geometry_test(ink_geometry_rect_cmake_test rect_cmake_test.cc
    absl::strings
    ink::geometry_test_matchers
  )
  ink_add_geometry_test(ink_geometry_segment_cmake_test segment_cmake_test.cc
    absl::strings
    ink::geometry_test_matchers
  )
  ink_add_geometry_test(ink_geometry_triangle_cmake_test triangle_cmake_test.cc
    absl::strings
  )
  ink_add_geometry_test(ink_geometry_vec_cmake_test vec_cmake_test.cc
    absl::hash_testing
    absl::strings
    ink::geometry_test_matchers
  )

  # Internal pure GoogleTest tests.
  ink_add_geometry_test(ink_geometry_internal_circle_test internal/circle_test.cc
    absl::str_format
    absl::strings
    ink::geometry_test_matchers
  )
  ink_add_geometry_test(ink_geometry_internal_convex_hull_helper_test internal/convex_hull_helper_test.cc)
  ink_add_geometry_test(ink_geometry_internal_generic_tessellator_test internal/generic_tessellator_test.cc
    ink::libtess2
  )
  ink_add_geometry_test(ink_geometry_internal_legacy_segment_intersection_test internal/legacy_segment_intersection_test.cc
    absl::strings
    ink::geometry_test_matchers
  )
  ink_add_geometry_test(ink_geometry_internal_legacy_triangle_contains_test internal/legacy_triangle_contains_test.cc)
  ink_add_geometry_test(ink_geometry_internal_legacy_vector_utils_test internal/legacy_vector_utils_test.cc)
  ink_add_geometry_test(ink_geometry_internal_static_rtree_test internal/static_rtree_test.cc
    absl::absl_check
    absl::span
    ink::geometry_test_matchers
    ink::types
  )

  # Internal mixed GoogleTest/FuzzTest files: fork-owned *_cmake_test.cc copies.
  ink_add_geometry_test(ink_geometry_internal_lerp_cmake_test internal/lerp_cmake_test.cc
    ink::color
    ink::color_test_matchers
    ink::geometry_test_matchers
    ink::types
    ink::types_test_matchers
  )
  ink_add_geometry_test(ink_geometry_internal_mesh_packing_cmake_test internal/mesh_packing_cmake_test.cc
    absl::absl_check
    absl::flat_hash_map
    absl::inlined_vector
    absl::span
    absl::status
    absl::status_matchers
    ink::geometry_test_matchers
    ink::types
  )
  ink_add_geometry_test(ink_geometry_internal_modulo_cmake_test internal/modulo_cmake_test.cc)
  ink_add_geometry_test(ink_geometry_internal_outline_processing_cmake_test internal/outline_processing_cmake_test.cc
    ink::geometry_internal_test_matchers
  )
  ink_add_geometry_test(ink_geometry_internal_outline_triangulation_cmake_test internal/outline_triangulation_cmake_test.cc)
  ink_add_geometry_test(ink_geometry_internal_polyline_processing_cmake_test internal/polyline_processing_cmake_test.cc
    ink::geometry_test_matchers
  )
  ink_add_geometry_test(ink_geometry_internal_predicates_cmake_test internal/predicates_cmake_test.cc)
endif()
