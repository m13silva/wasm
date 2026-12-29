cmake_minimum_required(VERSION 3.22)
project(jai_wasm64_freetype LANGUAGES C)

if(NOT CMAKE_C_COMPILER_TARGET STREQUAL "wasm64-unknown-unknown")
    message(FATAL_ERROR "This build requires the freestanding WASM64 toolchain")
endif()

get_filename_component(WORKSPACE "${CMAKE_CURRENT_LIST_DIR}/../../.." ABSOLUTE)
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(BUILD_TESTING OFF CACHE BOOL "" FORCE)

# Same optional dependency settings as the working Windows build_native.cmd
# project. Keep all default font drivers and the real setjmp error paths.
set(FT_DISABLE_ZLIB TRUE CACHE BOOL "" FORCE)
set(FT_DISABLE_BZIP2 TRUE CACHE BOOL "" FORCE)
set(FT_DISABLE_PNG TRUE CACHE BOOL "" FORCE)
set(FT_DISABLE_HARFBUZZ TRUE CACHE BOOL "" FORCE)
set(FT_DISABLE_BROTLI TRUE CACHE BOOL "" FORCE)
add_subdirectory("${WORKSPACE}/.ci-deps/freetype" freetype)
target_compile_definitions(freetype PRIVATE
    "FT_CONFIG_STANDARD_LIBRARY_H=<jai_freetype_stdlib.h>")
