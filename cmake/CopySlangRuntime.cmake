# Copies the Slang standard-library modules that live beside slang.dll into the
# runtime output directory. Slang loads these at runtime, so they must sit next
# to the deployed slang runtime.
#
# Invoked from a POST_BUILD step:
#   cmake -DSLANG_DIR=<dir of slang.dll> -DDEST_DIR=<exe dir> -P CopySlangRuntime.cmake

if(NOT DEFINED SLANG_DIR OR NOT DEFINED DEST_DIR)
  return()
endif()

file(GLOB _slang_modules
  "${SLANG_DIR}/slang.slang"
  "${SLANG_DIR}/gfx.slang"
  "${SLANG_DIR}/slang-standard-module-*")

foreach(_module IN LISTS _slang_modules)
  if(EXISTS "${_module}")
    file(COPY "${_module}" DESTINATION "${DEST_DIR}")
  endif()
endforeach()
