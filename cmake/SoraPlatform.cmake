# SoraEngine platform / architecture tokens.
#
# Mirrors the former Premake `%{cfg.system}` / `%{cfg.architecture}` values so
# final artifacts keep the `Binaries/<Cfg>-<system>-<arch>/<Target>` layout
# (e.g. Binaries/Debug-windows-x86_64/SoraEngine).

if(WIN32)
  set(SORA_SYSTEM "windows")
elseif(APPLE)
  set(SORA_SYSTEM "macosx")
elseif(UNIX)
  set(SORA_SYSTEM "linux")
else()
  set(SORA_SYSTEM "unknown")
endif()

if(CMAKE_SIZEOF_VOID_P EQUAL 8)
  if(CMAKE_SYSTEM_PROCESSOR MATCHES "^(aarch64|arm64|ARM64)$")
    set(SORA_ARCH "arm64")
  else()
    set(SORA_ARCH "x86_64")
  endif()
else()
  set(SORA_ARCH "x86")
endif()

set(SORA_OUTPUT_TAG "${SORA_SYSTEM}-${SORA_ARCH}")
