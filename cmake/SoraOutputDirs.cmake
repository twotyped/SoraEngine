# Redirects final build artifacts to the legacy Premake layout:
#
#   Binaries/<Cfg>-<system>-<arch>/<Target>/
#
# Intermediate/object files intentionally stay inside the CMake build tree
# (build/<preset>/...). Per-config properties are used instead of a generator
# expression so multi-config generators (VS, Ninja Multi-Config) do not append
# an extra configuration subdirectory.
function(sora_set_output_dirs target)
  set(_root "${CMAKE_SOURCE_DIR}")
  foreach(_cfg Debug Release)
    string(TOUPPER "${_cfg}" _CFG)
    set(_dir "${_root}/Binaries/${_cfg}-${SORA_OUTPUT_TAG}/${target}")
    set_target_properties(${target} PROPERTIES
      RUNTIME_OUTPUT_DIRECTORY_${_CFG} "${_dir}"
      LIBRARY_OUTPUT_DIRECTORY_${_CFG} "${_dir}"
      ARCHIVE_OUTPUT_DIRECTORY_${_CFG} "${_dir}"
      PDB_OUTPUT_DIRECTORY_${_CFG}     "${_dir}")
  endforeach()
endfunction()
