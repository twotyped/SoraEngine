# Applies compiler/linker options equivalent to the former Premake settings.
#
# NOTE: The dynamic CRT (/MDd, /MD) and Release optimization (/O2) are handled
# globally by CMAKE_MSVC_RUNTIME_LIBRARY and CMake's default Release flags, so
# they are not repeated here.
function(sora_configure_target target)
  if(MSVC)
    # Premake workspace: buildoptions { "/utf-8" }
    target_compile_options(${target} PRIVATE /utf-8)

    # Premake: symbols "on" in BOTH Debug and Release -> keep PDBs in Release.
    target_compile_options(${target} PRIVATE "$<$<CONFIG:Release>:/Zi>")
    target_link_options(${target} PRIVATE "$<$<CONFIG:Release>:/DEBUG>")
  endif()
endfunction()
