@echo off
setlocal EnableExtensions

REM ============================================================================
REM  SoraEngine project generation (CMake replacement for Premake).
REM
REM  Usage:
REM    GenerateProjectFiles.bat [preset] [Debug^|Release] [--build] [--clean]
REM
REM  preset : vs2026 | vs2022 | ninja-multi
REM           (default: auto-detect the newest installed Visual Studio)
REM  config : Debug (default) or Release
REM  --build: build the selected configuration after generating
REM  --clean: delete the preset build directory first
REM
REM  NOTE: the ninja-multi preset requires a Visual Studio Developer Prompt so
REM        that Ninja can locate the MSVC toolchain.
REM ============================================================================

cd /d "%~dp0"

set "PRESET="
set "CONFIG="
set "DO_BUILD=0"
set "DO_CLEAN=0"

:parse
if "%~1"=="" goto after_parse
if /I "%~1"=="--build" ( set "DO_BUILD=1" & shift & goto parse )
if /I "%~1"=="--clean" ( set "DO_CLEAN=1" & shift & goto parse )
if /I "%~1"=="Debug"   ( set "CONFIG=Debug" & shift & goto parse )
if /I "%~1"=="Release" ( set "CONFIG=Release" & shift & goto parse )
set "PRESET=%~1"
shift
goto parse
:after_parse

if "%CONFIG%"=="" set "CONFIG=Debug"

REM ---- Locate vswhere (ships with every Visual Studio / Build Tools install).
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" (
  echo [error] vswhere.exe not found. Install Visual Studio or the Build Tools.
  goto fail
)

REM ---- Locate vcpkg: prefer VCPKG_ROOT, otherwise use the VS-bundled vcpkg.
if not defined VCPKG_ROOT (
  for /f "usebackq tokens=*" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do (
    if exist "%%i\VC\vcpkg\vcpkg.exe" set "VCPKG_ROOT=%%i\VC\vcpkg"
  )
)
if not defined VCPKG_ROOT (
  echo [error] VCPKG_ROOT is not set and no VS-bundled vcpkg was found.
  echo         Set VCPKG_ROOT to a vcpkg clone and re-run.
  goto fail
)
echo [info] VCPKG_ROOT=%VCPKG_ROOT%

REM ---- Locate CMake: prefer PATH, otherwise use the VS-bundled CMake.
set "CMAKE_EXE=cmake"
where cmake >nul 2>nul
if errorlevel 1 (
  for /f "usebackq tokens=*" %%i in (`"%VSWHERE%" -latest -products * -property installationPath`) do (
    if exist "%%i\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe" (
      set "CMAKE_EXE=%%i\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe"
    )
  )
)

REM ---- Auto-detect the Visual Studio preset when none was supplied.
if "%PRESET%"=="" (
  set "VS_YEAR="
  for /f "usebackq tokens=*" %%v in (`"%VSWHERE%" -latest -products * -property catalog_productLineVersion`) do set "VS_YEAR=%%v"
  if "%VS_YEAR%"=="2026" (
    set "PRESET=vs2026"
  ) else (
    set "PRESET=vs2022"
  )
)
echo [info] preset=%PRESET% config=%CONFIG%

if "%DO_CLEAN%"=="1" (
  if exist "build\%PRESET%" (
    echo [info] removing build\%PRESET%
    rmdir /s /q "build\%PRESET%"
  )
)

echo [info] configuring...
"%CMAKE_EXE%" --preset "%PRESET%"
if errorlevel 1 goto fail

if "%DO_BUILD%"=="1" (
  echo [info] building...
  "%CMAKE_EXE%" --build --preset "%PRESET%-%CONFIG%"
  if errorlevel 1 goto fail
)

echo.
echo [done] Generated build\%PRESET%
if /I "%PRESET%"=="vs2022" echo        Solution: build\%PRESET%\SoraEngine.sln
if /I "%PRESET%"=="vs2026" echo        Solution: build\%PRESET%\SoraEngine.sln
goto maybe_pause

:fail
echo.
echo [error] Project generation failed.
endlocal
exit /b 1

:maybe_pause
REM Pause only when launched by double-click (command line references this file).
echo %cmdcmdline% | find /i "%~nx0" >nul
if not errorlevel 1 pause
endlocal
exit /b 0
