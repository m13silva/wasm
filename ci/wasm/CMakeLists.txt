cmake_minimum_required(VERSION 3.22)
project(builder_wasm_libraries LANGUAGES C CXX)

if(NOT EMSCRIPTEN)
    message(FATAL_ERROR "Configure with emcmake: this project builds WASM64, not native libraries")
endif()
include(CheckTypeSize)
check_type_size("void*" WASM_POINTER_SIZE LANGUAGE C)
if(NOT WASM_POINTER_SIZE EQUAL 8)
    message(FATAL_ERROR "WASM64 requires -sMEMORY64=1 in both C and C++ compiler flags")
endif()

get_filename_component(WORKSPACE "${CMAKE_CURRENT_LIST_DIR}/../.." ABSOLUTE)
set(DEPS_ROOT "${WORKSPACE}/.ci-deps" CACHE PATH "Downloaded, pinned upstream source trees")
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(BUILD_TESTING OFF CACHE BOOL "" FORCE)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Box2D is a subproject to avoid its standalone Emscripten pthread flags.
# This bundle deliberately uses one worker and no SIMD or shared memory.
set(BOX2D_DISABLE_SIMD ON CACHE BOOL "" FORCE)
set(BOX2D_SAMPLES OFF CACHE BOOL "" FORCE)
set(BOX2D_UNIT_TESTS OFF CACHE BOOL "" FORCE)
set(BOX2D_BENCHMARKS OFF CACHE BOOL "" FORCE)
set(BOX2D_DOCS OFF CACHE BOOL "" FORCE)
set(BOX2D_VALIDATE OFF CACHE BOOL "" FORCE)
set(BOX2D_PROFILE OFF CACHE BOOL "" FORCE)
add_subdirectory("${DEPS_ROOT}/box2d" box2d EXCLUDE_FROM_ALL)
target_sources(box2d PRIVATE "${WORKSPACE}/examples/jai_box2d/inlines.c")

set(FT_DISABLE_ZLIB ON CACHE BOOL "" FORCE)
set(FT_DISABLE_BZIP2 ON CACHE BOOL "" FORCE)
set(FT_DISABLE_PNG ON CACHE BOOL "" FORCE)
set(FT_DISABLE_HARFBUZZ ON CACHE BOOL "" FORCE)
set(FT_DISABLE_BROTLI ON CACHE BOOL "" FORCE)
set(FT_DISABLE_HVF ON CACHE BOOL "" FORCE)
add_subdirectory("${DEPS_ROOT}/freetype" freetype EXCLUDE_FROM_ALL)
if(NOT TARGET Freetype::Freetype)
    add_library(Freetype::Freetype ALIAS freetype)
endif()

set(RMLUI_FONT_ENGINE freetype CACHE STRING "" FORCE)
set(RMLUI_SAMPLES OFF CACHE BOOL "" FORCE)
set(RMLUI_TESTS OFF CACHE BOOL "" FORCE)
set(RMLUI_LUA_BINDINGS OFF CACHE BOOL "" FORCE)
set(RMLUI_LOTTIE_PLUGIN OFF CACHE BOOL "" FORCE)
set(RMLUI_SVG_PLUGIN OFF CACHE BOOL "" FORCE)
set(RMLUI_HARFBUZZ_SAMPLE OFF CACHE BOOL "" FORCE)
set(RMLUI_PRECOMPILED_HEADERS OFF CACHE BOOL "" FORCE)
set(RMLUI_WARNINGS_AS_ERRORS OFF CACHE BOOL "" FORCE)
add_subdirectory("${DEPS_ROOT}/RmlUi" rmlui EXCLUDE_FROM_ALL)

add_library(rmlui_shim STATIC "${WORKSPACE}/examples/rmlui-jai/shim/rmlui_shim.cpp")
target_include_directories(rmlui_shim PUBLIC "${WORKSPACE}/examples/rmlui-jai/shim")
target_link_libraries(rmlui_shim PUBLIC rmlui_core Freetype::Freetype)

add_executable(wasm_smoke smoke.cpp)
target_link_libraries(wasm_smoke PRIVATE box2d rmlui_shim)
set_target_properties(wasm_smoke PROPERTIES OUTPUT_NAME smoke SUFFIX .mjs)
target_link_options(wasm_smoke PRIVATE
    "--no-entry"
    "-sMEMORY64=1" "-sWASM_BIGINT=1" "-sMODULARIZE=1"
    "-sEXPORT_ES6=1" "-sENVIRONMENT=node,web" "-sALLOW_MEMORY_GROWTH=1"
    "-sFILESYSTEM=1" "-sASSERTIONS=1" "-sERROR_ON_UNDEFINED_SYMBOLS=1"
    "-sEXPORTED_FUNCTIONS=['_smoke_pointer_size','_smoke_address','_smoke_box2d','_smoke_freetype','_smoke_rmlui']"
)

file(GENERATE OUTPUT "${CMAKE_BINARY_DIR}/artifacts.json" CONTENT
"{\n  \"libbox2d.a\": \"$<TARGET_FILE:box2d>\",\n  \"librmlui.a\": \"$<TARGET_FILE:rmlui_core>\",\n  \"libfreetype.a\": \"$<TARGET_FILE:freetype>\",\n  \"librmlui_shim.a\": \"$<TARGET_FILE:rmlui_shim>\"\n}\n")
