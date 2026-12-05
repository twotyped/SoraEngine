# RuntimeSandbox console executable (GUI subsystem in non-Debug builds).
add_executable(RuntimeSandbox)

sora_configure_target(RuntimeSandbox)

file(GLOB_RECURSE SORA_SANDBOX_SOURCES CONFIGURE_DEPENDS
  "${CMAKE_CURRENT_SOURCE_DIR}/Source/*.h"
  "${CMAKE_CURRENT_SOURCE_DIR}/Source/*.cpp")

# Shader sources are shown in the IDE but never compiled into the binary.
file(GLOB_RECURSE SORA_SANDBOX_SHADERS CONFIGURE_DEPENDS
  "${CMAKE_CURRENT_SOURCE_DIR}/Source/*.slang")
set_source_files_properties(${SORA_SANDBOX_SHADERS} PROPERTIES HEADER_FILE_ONLY TRUE)

target_sources(RuntimeSandbox PRIVATE ${SORA_SANDBOX_SOURCES} ${SORA_SANDBOX_SHADERS})

target_include_directories(RuntimeSandbox PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/Source")

# SORA_DYNAMIC_LINK, SORA_PLATFORM_WINDOWS and the GLM_* macros are inherited
# from SoraEngine's PUBLIC interface; only the per-config tags are added here.
target_compile_definitions(RuntimeSandbox PRIVATE
  $<$<CONFIG:Debug>:SORA_DEBUG>
  $<$<CONFIG:Release>:SORA_RELEASE>
)

target_link_libraries(RuntimeSandbox PRIVATE SoraEngine)

# Non-Debug builds use the Windows GUI subsystem (no console window). This
# replaces the MSVC-only `#pragma comment(linker, ...)` that used to live in
# SandboxApplication.h. The explicit entry point is required because the client
# still defines `main` rather than `WinMain`.
set_target_properties(RuntimeSandbox PROPERTIES WIN32_EXECUTABLE "$<CONFIG:Release>")
if(MSVC)
  target_link_options(RuntimeSandbox PRIVATE "$<$<CONFIG:Release>:/ENTRY:mainCRTStartup>")
elseif(WIN32)
  target_link_options(RuntimeSandbox PRIVATE "$<$<CONFIG:Release>:-mwindows>")
endif()

# Preserve the former Premake `debugdir` / `startproject` VS behaviour.
set_target_properties(RuntimeSandbox PROPERTIES
  VS_DEBUGGER_WORKING_DIRECTORY "${CMAKE_SOURCE_DIR}"
  VS_STARTUP_PROJECT RuntimeSandbox)

# Mirror the former Premake `vpaths` (cosmetic VS filters).
source_group(TREE "${CMAKE_CURRENT_SOURCE_DIR}/Source" PREFIX ""
  FILES ${SORA_SANDBOX_SOURCES} ${SORA_SANDBOX_SHADERS})

sora_set_output_dirs(RuntimeSandbox)

# Stage the engine DLL next to the executable (replaces the Premake post-build
# copy of SoraEngine.dll). vcpkg DLLs are handled by VCPKG_APPLOCAL_DEPS.
add_custom_command(TARGET RuntimeSandbox POST_BUILD
  COMMAND ${CMAKE_COMMAND} -E copy_if_different
    "$<TARGET_FILE:SoraEngine>" "$<TARGET_FILE_DIR:RuntimeSandbox>"
  VERBATIM)

# Slang loads its standard-library modules at runtime; they must sit beside the
# deployed slang runtime, so stage them next to the executable too.
add_custom_command(TARGET RuntimeSandbox POST_BUILD
  COMMAND ${CMAKE_COMMAND}
    "-DSLANG_DIR=$<TARGET_FILE_DIR:slang::slang>"
    "-DDEST_DIR=$<TARGET_FILE_DIR:RuntimeSandbox>"
    -P "${CMAKE_SOURCE_DIR}/cmake/CopySlangRuntime.cmake"
  VERBATIM)

# Copy shader sources next to the executable so the standalone VFS fallback
# (`<exe>/Shaders`) works. Runtime Slang compilation is unchanged; offline
# compiled shader outputs can be staged here later.
set(SORA_SHADER_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/Source/Shaders"
    CACHE PATH "Directory containing .slang shader sources to stage next to the executable")
if(EXISTS "${SORA_SHADER_SOURCE_DIR}")
  add_custom_command(TARGET RuntimeSandbox POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_directory
      "${SORA_SHADER_SOURCE_DIR}"
      "$<TARGET_FILE_DIR:RuntimeSandbox>/Shaders"
    VERBATIM)
else()
  message(STATUS "SoraEngine: no shader source directory at '${SORA_SHADER_SOURCE_DIR}' (nothing staged).")
endif()
