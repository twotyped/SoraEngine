# SoraEngine root build script (CMake 3.24+).
#
# Replaces the Premake workspace (premake5.lua). Visual Studio remains the
# primary workflow; Ninja and other generators are supported for CLI/CI via
# CMakePresets.json.
#
# Dependencies come from the vcpkg manifest (vcpkg.json) through the vcpkg
# toolchain file configured in CMakePresets.json (VCPKG_ROOT must be set).

cmake_minimum_required(VERSION 3.24)

# Keep the dynamic CRT (/MDd, /MD) to match the vcpkg x64-windows triplet and
# the former Premake `staticruntime "off"` setting. Must be set before targets.
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>DLL")

project(SoraEngine VERSION 0.1.0 LANGUAGES CXX)

# Premake defined exactly two configurations.
if(CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_CONFIGURATION_TYPES "Debug;Release" CACHE STRING "SoraEngine build configurations" FORCE)
endif()

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")
include(SoraPlatform)
include(SoraCompilerOptions)
include(SoraOutputDirs)

option(SORA_BUILD_SANDBOX "Build the RuntimeSandbox executable" ON)

# Locate third-party dependencies once at the top level so the imported targets
# are visible to every subdirectory. All packages are provided by the vcpkg
# manifest (vcpkg.json) via the toolchain file set in CMakePresets.json.
find_package(spdlog CONFIG REQUIRED)
find_package(glm CONFIG REQUIRED)
find_package(Vulkan REQUIRED)
find_package(VulkanMemoryAllocator CONFIG REQUIRED)
find_package(slang CONFIG REQUIRED)

add_subdirectory(SoraEngine)

if(SORA_BUILD_SANDBOX)
  add_subdirectory(RuntimeSandbox)
endif()
