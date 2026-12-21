# Ink CMake Fork

This repository is a local-only fork of [google/ink](https://github.com/google/ink)
being converted to build with CMake. The handwritten-notes application is a
separate project and is not part of this repository.

## Upstream pin

- Upstream repository: https://github.com/google/ink.git
- Upstream remote name: `upstream`
- Upstream base commit: `ef0757237676496670018a211084ed5347533f3c`
- Base commit subject: Replace legacy predicates in `FindLastTriangleContainingSegmentEnd`
- Upstream module version: `1.1.0`
- Fork branch: `cmake`
- Fork status: local only (no personal GitHub remote configured)

## Fork goal

Provide a CMake-only build (CMake >= 3.28, C++20, Ninja, CMakePresets.json) for
the Ink subset below, without requiring any Bazel command to configure, build,
or test the fork. Upstream Bazel build files are intentionally kept alongside
the CMake files to keep upstream merges clean; no Bazel command is required to
configure, build, or test the fork.

## Verified v1 scope (at the base commit)

Kept production packages:

- `ink/types` and `ink/types/internal`
- `ink/color`
- `ink/geometry` and `ink/geometry/internal`, including the libtess2-backed
  `tessellator` and `generic_tessellator` targets
- `ink/brush` (non-JNI code, including
  `internal/brush_family_internal_accessor.h`)
- `ink/strokes`, `ink/strokes/input`, `ink/strokes/input/internal`,
  `ink/strokes/internal` (including `brush_tip_extruder` and
  `stroke_input_modeler`, but excluding `internal/jni`)
- `ink/rendering/common`
- `ink/rendering/opengl` (renderer and non-JNI helpers; excludes
  `opengl_renderer_jni.cc`, `opengl_renderer_native.cc`,
  `opengl_renderer_native.h`, and the `jni`/`cinterop` targets)

Shader inputs kept from `ink/rendering/webgpu`:

- `ink/rendering/webgpu/StrokeShader.wgsl`
- the conversion logic from `ink/rendering/webgpu/wgsl_to_glsl_naga.rs`,
  adapted into the standalone Cargo tool `tools/wgsl_to_glsl_naga` (not part
  of normal CMake builds); its generated GLSL outputs and raw-string wrappers
  are checked in

Dropped from the build:

- `ink/storage` and all `.proto` usage/Protobuf
- `ink/rendering/webgpu` C++ renderer and Dawn/Tint
- `ink/rendering/metal`, `ink/rendering/skia`, `ink/rendering/android`
- `ink/jni`, `ink/kmp`, all `*/internal/jni` packages
- JNI/native renderer helpers
- FuzzTest/fuzz tests, Google Benchmark/benchmarks
- Emscripten, Skia, ICU, rules_rust/rules_go

Test-only helpers that depend on storage/protobuf (for example
`ink/geometry:mesh_test_helpers` and `ink/strokes/input:recorded_test_inputs`)
are not ported. Tests that need storage, Protobuf, FuzzTest, benchmarks, or JNI
will be excluded.

## Dependency and toolchain pins

- Abseil (`@abseil-cpp`): `20260526.0`
- libtess2 (`@libtess2`): commit `446bae6dfb4c3efb43cb2764379574dcb4f0ee6c`
  (kept for `ink/geometry:tessellator` and
  `ink/geometry/internal:generic_tessellator`)
- GoogleTest (`@googletest`): `1.17.0.bcr.2` (tests only; compiled as C++17)
- Naga: `31.0.1`, features `glsl-out` and `wgsl-in`, no default features
  (shader regeneration only)
- Windows compiler baseline: clang-cl 22.1.6 with the MSVC toolchain/environment
- Android compile-check NDK: `27.0.12077973`
- Linux verification: deferred for now (WSL or CI); not yet run

## Fork modifications

- Added this provenance file.
- Added the standalone CMake skeleton (`CMakeLists.txt`, `CMakePresets.json`,
  `tests/smoke_test.cc`) with Abseil supplied by `FetchContent`.
- Updated `.gitignore` to ignore CMake build trees.
- Ported `ink/types` and `ink/color` to CMake as `ink::types` and `ink::color`,
  with CTest GoogleTest targets. GoogleTest is fetched at tag `v1.17.0` for
  tests only; Abseil test helpers are enabled when `INK_BUILD_TESTS=ON`.
- Left upstream test files untouched. Fork-owned CMake copies
  (`ink/types/duration_cmake_test.cc`, `ink/color/color_cmake_test.cc`, and
  `ink/color/color_space_cmake_test.cc`) contain the regular GoogleTest cases
  with FuzzTest-only cases and helpers removed. The color copy uses the literal
  death-test pattern `Premultiplied` because GoogleTest's Windows simple-regex
  engine does not support `[Pp]` character classes.

- Switched the Windows CMake preset from `cl` (MSVC) to `clang-cl` for C and
  C++ and enabled `/Zc:__cplusplus`. Fetched GoogleTest/GoogleMock targets are
  compiled at their supported C++17 baseline (Ink targets remain C++20) to
  avoid the clang 22 `-Wcharacter-conversion` warning becoming an error under
  the GoogleTest `-Werror` setting.
- Added libtess2 at commit `446bae6dfb4c3efb43cb2764379574dcb4f0ee6c` via
  `FetchContent`. `cmake/libtess2` builds it as `ink::libtess2`; a checked-in
  compatibility header supports Ink's upstream `libtess2/tesselator.h` include
  without modifying Ink.
- Ported `ink/geometry` and `ink/geometry/internal` as one combined
  `ink::geometry` target because the two packages depend on each other; test
  helpers are `ink::geometry_test_matchers` and
  `ink::geometry_internal_test_matchers`. Upstream GoogleTest test files are
  used unchanged where possible; the 15 mixed GoogleTest/FuzzTest files have
  fork-owned `*_cmake_test.cc` copies with FuzzTest cases and helpers removed.
  Tests requiring storage/protobuf test helpers, FuzzTest, or benchmarks are
  excluded.
- Ported `ink/strokes/input` as `ink::strokes_input` (including
  `internal/stroke_input_validation_helpers`), with test helpers
  `ink::strokes_input_type_matchers` and
  `ink::strokes_input_synthetic_test_inputs`. Pure upstream tests are used
  unchanged; mixed GoogleTest/FuzzTest files have fork-owned `*_cmake_test.cc`
  copies with FuzzTest cases/helpers removed. `recorded_test_inputs`,
  FuzzTest/benchmark targets, and tests needing storage/protobuf helpers are
  excluded.
- Ported `ink/brush` (excluding JNI and FuzzTest helpers) as a combined
  `ink::brush` target. Upstream `brush_test.cc`, `brush_tip_test.cc`, and
  `stock_brushes_test.cc` are used unchanged; fork-owned `*_cmake_test.cc`
  copies of the six mixed GoogleTest/FuzzTest files omit FuzzTest cases and
  helpers. Test helpers `ink::brush_type_matchers` and
  `ink::brush_stock_brushes_test_params` are built only when
  `INK_BUILD_TESTS=ON`; `fuzz_domains_test.cc` and `fuzz_domains.*` are
  excluded. Windows clang-cl CTest run: 45/45 passed.

- `ink/strokes/internal/noise_generator.cc`: replaced
  `std::uniform_real_distribution<float>` with an explicit
  `std::minstd_rand`-to-`[0, 1)` float conversion so the generated noise
  sequence is identical across standard libraries (MSVC STL and libstdc++)
  and matches the upstream golden test.
- Ported `ink/strokes/internal` as one combined `ink::strokes_internal` target
  covering its top-level sources, `brush_tip_extruder`, and
  `stroke_input_modeler` (32 production `.cc` files; JNI excluded). Pure
  upstream tests are used unchanged; mixed GoogleTest/FuzzTest files have
  fork-owned `*_cmake_test.cc` copies with FuzzTest cases/helpers removed.
  `stroke_subtraction_test`, benchmarks, `fuzz_domains.*`, and tests needing
  storage/protobuf helpers are excluded. Windows clang-cl CTest run after 6B:
  87/87 passed.
- Ported top-level `ink/strokes` as `ink::strokes` (`stroke`,
  `in_progress_stroke`, `stroke_paint_animation_clock`). Upstream
  `in_progress_stroke_test.cc` and `stroke_paint_animation_clock_test.cc` are
  used unchanged. `stroke_test.cc` has a fork-owned `stroke_cmake_test.cc`
  copy with FuzzTest cases/helpers removed; the three pure test helpers it
  needs from `ink/geometry:mesh_test_helpers` are provided by the fork-owned
  `ink/geometry/mesh_test_helpers_cmake.cc` target
  `ink::geometry_mesh_test_helpers`, avoiding the storage/protobuf `LoadMesh`
  dependency of the upstream helper. Upstream `mesh_test_helpers.{h,cc}`
  remains untouched. `stroke_benchmark` is excluded. Windows clang-cl CTest
  run after Step 6: 90/90 passed.

- Added the standalone Rust shader tool `tools/wgsl_to_glsl_naga` (Cargo,
  edition 2021, pinned `naga = "=31.0.1"` with `glsl-out` and `wgsl-in`, no
  default features; `Cargo.lock` committed). `src/main.rs` adapts
  `ink/rendering/webgpu/wgsl_to_glsl_naga.rs` with the same CLI and unit test,
  plus an optional `--raw-string` flag that emits the upstream-style
  `R"glsl(...)glsl"` raw-string literal directly. Generated Naga GLSL ES 3.00
  outputs are checked in at
  `ink/rendering/webgpu/StrokeShader_vertex.glsl` and
  `ink/rendering/webgpu/StrokeShader_fragment.glsl`; raw-string wrappers are
  checked in at
  `ink/rendering/opengl/StrokeShader_vertex.glsl.string` and
  `ink/rendering/opengl/StrokeShader_fragment.glsl.string`. Normal CMake builds
  never invoke Cargo or Naga. `.gitignore` ignores
  `tools/wgsl_to_glsl_naga/target/`.
  - Ported `ink/rendering/common` as a combined `ink::rendering_common` target
  (`stroke_attribute_helpers`, `tiling_texture_transform`,
  `wgsl_shader_helpers`) with upstream GoogleTest tests
  `tiling_texture_transform_test.cc` and `wgsl_shader_helpers_test.cc` used
  unchanged. Windows clang-cl CTest run after 8A: 92/92 passed.
- Ported the non-JNI `ink/rendering/opengl` sources as a combined
  `ink::rendering_opengl` target (`embedded_shaders.h`, `gl_functions`,
  `gl_pipeline_resources`, `opengl_renderer`, `opengl_texture_store`,
  `scoped_gl_state`, `shader_uniforms`); `opengl_renderer_native.{h,cc}` and
  `opengl_renderer_jni.cc` are excluded. The checked-in
  `StrokeShader_{vertex,fragment}.glsl.string` files are included directly via
  the project include root, with no CMake or Cargo invocation at build time.
  `gl_functions.cc` links `${CMAKE_DL_LIBS}` where needed for dynamic GL symbol
  lookup on Linux/Android and uses the test resolver or returns not-found on
  Windows. Upstream `gl_functions_test.cc`, `opengl_texture_store_test.cc`, and
  `shader_uniforms_test.cc` are used unchanged. Windows clang-cl CTest run
  after Step 8: 95/95 passed.

- Added `android-arm64` configure and build presets for Android arm64-v8a
  cross-compilation (`ANDROID_ABI=arm64-v8a`, `ANDROID_PLATFORM=android-21`,
  `INK_BUILD_TESTS=OFF`, toolchain from `ANDROID_NDK_HOME`). Verified with NDK
  `27.0.12077973`: the production build completed all 391 targets and produced
  arm64-v8a static libraries for every kept Ink target.
- Linux build/test verification is deferred for now. Windows clang-cl CTest
  remains 95/95 passed after Step 8.

## License

Upstream Ink is licensed under the Apache License, Version 2.0. See `LICENSE`.
Upstream copyright headers are preserved, and new fork files should carry the
same license notice where applicable.

libtess2 is fetched at a pinned upstream commit and is distributed under the SGI
Free Software License B; its upstream `LICENSE.txt` remains with the fetched
source.
