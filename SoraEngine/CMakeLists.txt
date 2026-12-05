# SoraEngine runtime shared library (DLL on Windows).
add_library(SoraEngine SHARED)
add_library(Sora::SoraEngine ALIAS SoraEngine)

sora_configure_target(SoraEngine)

# Premake globbed Source/**.{h,cpp,slang}. CONFIGURE_DEPENDS keeps the IDE and
# build graph in sync when files are added without re-running CMake by hand.
file(GLOB_RECURSE SORA_ENGINE_SOURCES CONFIGURE_DEPENDS
  "${CMAKE_CURRENT_SOURCE_DIR}/Source/*.h"
  "${CMAKE_CURRENT_SOURCE_DIR}/Source/*.cpp")

# Shader sources are shown in the IDE but never compiled into the binary.
file(GLOB_RECURSE SORA_ENGINE_SHADERS CONFIGURE_DEPENDS
  "${CMAKE_CURRENT_SOURCE_DIR}/Source/*.slang")
set_source_files_properties(${SORA_ENGINE_SHADERS} PROPERTIES HEADER_FILE_ONLY TRUE)

target_sources(SoraEngine PRIVATE ${SORA_ENGINE_SOURCES} ${SORA_ENGINE_SHADERS})

# Public include root matches the former `includedirs { SoraEngine/Source }`,
# so consumers keep using <Core/...> and <Runtime/...>.
target_include_directories(SoraEngine PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/Source")

# Engine build macro (private) plus the public contract macros that were
# previously duplicated on both Premake projects.
target_compile_definitions(SoraEngine PRIVATE SORA_BUILD_DLL)
target_compile_definitions(SoraEngine PUBLIC
  SORA_DYNAMIC_LINK
  SORA_PLATFORM_WINDOWS
  GLM_FORCE_RADIANS
  GLM_FORCE_DEPTH_ZERO_TO_ONE
  GLM_ENABLE_EXPERIMENTAL
)
target_compile_definitions(SoraEngine PUBLIC
  $<$<CONFIG:Debug>:SORA_DEBUG>
  $<$<CONFIG:Release>:SORA_RELEASE>
)

# Dev-only source root used by VFSSubsystem to locate shaders. PUBLIC so every
# translation unit that includes VFSSubsystem.h sees the same value (Debug only,
# matching the former Premake `filter "configurations:Debug"` define).
target_compile_definitions(SoraEngine PUBLIC
  "$<$<CONFIG:Debug>:SORA_SOURCE_DIR=\"${CMAKE_SOURCE_DIR}\">"
)

# SoraEngine's public headers include Vulkan, GLM, spdlog, Slang and VMA, so
# every dependency must be part of the PUBLIC link interface.
target_link_libraries(SoraEngine
  PUBLIC
    spdlog::spdlog
    glm::glm
    Vulkan::Vulkan
    GPUOpen::VulkanMemoryAllocator
    slang::slang
)

sora_set_output_dirs(SoraEngine)
