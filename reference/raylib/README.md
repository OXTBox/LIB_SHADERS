# raylib's own shaders: reference for LIB_SHADERS

27 Nov 2026, Claude (Opus 5.5), on the owner's word: "LIB_SHADERS need to use raylib-master ... demonstrate the
entire raylib Examples folder if we can, as is the tradition of fancy raylib bridge society".

## Where the raylib clone is now

- **`~/projects/LIB_BIN/raylib/6.5-dev-master/`** (moved 27 Nov from `LIB_LLMIN/xt3d/raylib-master`; LIB_BIN =
  third-party code, git-ignored, row in LIB_BIN/MANIFEST.md). Full raylib source, master = **6.5-dev**, 98 MB,
  each file with a Windows `:Zone.Identifier` twin (harmless, ignore).
- Its `examples/` folder: **227 examples** (.c) + resources, `examples_list.txt` (name, difficulty stars, author).
- Our engines are older: the xt3d bridge DLL is built on raylib **6.2**; xtalk_py's Python raylib is **6.2.0.0**.
  The examples mostly still fit (the bridge's plan found one new function name); check each one as it is written.

| category | examples | ★ | ★★ | ★★★ | ★★★★ | resources |
|---|---|---|---|---|---|---|
| core | 49 | 20 | 17 | 10 | 2 | 80 KB |
| shapes | 45 | 11 | 19 | 11 | 4 | - |
| textures | 33 | 8 | 12 | 11 | 2 | 2.9 MB |
| text | 17 | 6 | 3 | 4 | 4 | 9.9 MB |
| models | 32 | 8 | 11 | 6 | 7 | 19 MB |
| shaders | 36 | 0 | 12 | 15 | 9 | 14 MB |
| audio | 11 | 4 | 2 | 3 | 2 | 1.8 MB |
| others | 4 | (not in the list) | | | | 1.7 MB |

## What is copied here

- `glsl330/`: the 63 GLSL 3.30 shader files (.fs/.vs) of raylib's shader examples, as they are (zlib licence:
  `LICENSE_raylib_zlib.txt`). GLSL 3.30 is what our Python windows and the bridge run (OpenGL 3.3, also through
  the d3d12 GPU path). The glsl100/120/430 copies stay in LIB_BIN (web / old GL / compute).
- Our own files stay in `../../shaders/` (MIT). When one of ours borrows from a raylib file, its header says which.

## The 36 shader examples, and what each means for us

"For LIB_SHADERS" = what it gives the Python windows' LiveCode effects (x1-09) or the stacks. rlgl = calls to
raylib's low-level GL layer (the bridge lacks most); gui = raygui sliders.

| example | shader files | needs | for LIB_SHADERS |
|---|---|---|---|
| shaders_postprocessing | bloom blur cross_hatching cross_stitching dream_vision fisheye grayscale pixelizer posterization predator scanlines sobel | - | **the big one**: 12 full-window looks; bloom/blur = the aura he misses; scanlines/pixelizer = the 1983 arcade look |
| shaders_texture_outline | outline | - | outline of a picture's shape: a cheaper outerGlow for images and text |
| shaders_rounded_rectangle | base.vs rounded_rectangle | - | rounded rect with its own shadow + border in one pass: LiveCode's roundRect + dropShadow |
| shaders_simple_mask | mask | - | masks (blendMode / ink work later) |
| shaders_multi_sample2d | color_mix | - | two pictures mixed: colorOverlay with blend modes |
| shaders_model_shader / shaders_shapes_textures | grayscale | - | the simplest pattern to copy first |
| shaders_palette_switch | palette_switch | - | 1-bit / palette games (LIB_BIT sprites) |
| shaders_custom_uniform | swirl | - | uniforms from xTalk (mouse position) |
| shaders_texture_waves / texture_tiling / texture_rendering | wave / tiling / cubes_panning | - | water, tiled floors, scrolling backgrounds |
| shaders_julia_set / mandelbrot_set / eratosthenes_sieve / ascii_rendering | julia_set / mandelbrot_set / eratosthenes / ascii | - | full-screen show pieces; ascii = a Vibecode3D look |
| shaders_game_of_life | game_of_life | gui 6 | ping-pong render textures |
| shaders_color_correction | color_correction | gui 5 | brightness/contrast/saturation: an Options-screen setting (s1-01) |
| shaders_basic_lighting / fog_rendering / basic_pbr / normalmap_rendering / spotlight_rendering | lighting(.vs) fog pbr normalmap spotlight | rlights.h (lights = uniforms) | 3D lighting for xt3d games |
| shaders_cel_shading | cel(.vs) outline_hull(.vs) | rlgl 3 | toon + outline hull: a Vector/Lean look in 3D |
| shaders_raymarching_rendering | raymarching | - | LIB_RAYCAST's cousin on the GPU |
| shaders_mesh_instancing | lighting lighting_instancing.vs | rlgl 1 | many copies of one mesh (city, crowds) |
| shaders_lights_bloom | lights_bloom(.vs) lights_bloom_post | rlgl 1 | glowing lights in 3D (Photon Ball, Tron-like) |
| shaders_vertex_displacement | vertex_displacement(.vs) | rlgl 5 | moving terrain |
| shaders_lightmap_rendering | lightmap(.vs) | rlgl 6 | baked light |
| shaders_hot_reloading | reload | rlgl 2 | edit a shader while it runs: a tool for us |
| shaders_depth_rendering / depth_writing / hybrid_rendering / shadowmap_rendering / deferred_rendering / rlgl_compute | depth_* hybrid_* shadowmap gbuffer deferred_shading (compute: none) | rlgl 12-50 | deep GL: later, after the rlgl helpers |

Outside the shaders folder, these also load shaders: text_font_sdf, text_3d_drawing, audio_spectrum_visualizer,
models_loading_vox, models_skybox_rendering, models_animation_blending, models_animation_blend_custom,
models_animation_gpu_skinning, core_vr_simulator, raylib_opengl_interop.

## Demonstrating the whole Examples folder (the owner's intent)

Already planned on the bridge side (Engine 2, xt3d): `xt3D_Raylib_Livecode_Bridge/reference/raylib_examples/
PLAN_OUR_EXAMPLES.md` (26 Nov): each example rewritten as xTalk calling xt3d. 130 of 227 doable with today's
bridge, 97 need new bridge calls (cheapest first: shader.locs setter, FontInfo, SetShaderValueV, immediate rlgl).
10 built on the bridge branch `raylib-examples` (examples_xt/), not yet run in a window.

New since then: xtalk_py runs the xt3d calls on Python raylib (493 generated calls, 248/248 against the real
bridge), so **the same xTalk example scripts can run in both** LiveCode+bridge and the Python runtime. A
demonstration = an Examples browser (category list, run one, see its source), like raylib's web page of examples.
Shader examples come first for LIB_SHADERS: postprocessing (12 looks in one example), texture_outline,
rounded_rectangle, simple_mask, grayscale. Not built; waits for his word and a Tube bubble.
