@echo off
setlocal EnableExtensions
title Venture - Windows build

set "ROOT=%~dp0"
cd /d "%ROOT%" || goto :failed
if not defined VENTURE_BUILD_JOBS set "VENTURE_BUILD_JOBS=4"

echo.
echo ============================================================
echo  Venture Windows x64 - automatic build and package
echo ============================================================
echo  Source: %ROOT%
echo  Jobs:   %VENTURE_BUILD_JOBS%
echo.

set "PYTHON=python"
where python >nul 2>nul
if errorlevel 1 (
    set "PYTHON=py -3"
) else (
    python -c "import sys; raise SystemExit(0 if sys.version_info >= (3,11) else 1)"
    if errorlevel 1 set "PYTHON=py -3"
)

%PYTHON% -c "import sys; raise SystemExit(0 if sys.version_info >= (3,11) else 1)"
if errorlevel 1 (
    echo ERROR: Python 3.11 or newer was not found.
    echo Install Python 3.11+ and make it available as python or py.
    goto :failed
)

where git >nul 2>nul
if errorlevel 1 (
    echo ERROR: Git for Windows is required because the FFmpeg build uses Git Bash.
    echo Install Git for Windows, then run this file again.
    goto :failed
)

rem Find native GnuPG/Gpg4win executables. FFmpeg verifies its pinned release.
set "GPG_DIR="
for %%D in ("%ProgramFiles%\GnuPG\bin" "%ProgramFiles(x86)%\GnuPG\bin" "%ProgramFiles%\Gpg4win\bin") do (
    if exist "%%~D\gpg.exe" if exist "%%~D\gpgv.exe" set "GPG_DIR=%%~D"
)
if defined GPG_DIR set "PATH=%GPG_DIR%;%PATH%"

where gpg.exe >nul 2>nul
if errorlevel 1 (
    echo ERROR: GnuPG was not found.
    echo Install Gpg4win from https://www.gpg4win.org/ and run this file again.
    goto :failed
)
where gpgv.exe >nul 2>nul
if errorlevel 1 (
    echo ERROR: gpgv.exe was not found. Reinstall Gpg4win with its default components.
    goto :failed
)

echo.
echo [1/5] Provision pinned toolchains, JDK, ANGLE and verified FFmpeg...
%PYTHON% tools\bootstrap.py --jdk --angle
if errorlevel 1 goto :failed

if not exist ".deps\cmake\bin\cmake.exe" (
    echo ERROR: CMake was not provisioned.
    goto :failed
)

echo.
echo [2/5] Configure Windows Release...
".deps\cmake\bin\cmake.exe" --preset windows-release -DVENTURE_BUILD_TESTS=OFF
if errorlevel 1 goto :failed

echo.
echo [3/5] Compile Venture...
".deps\cmake\bin\cmake.exe" --build --preset windows-release --parallel %VENTURE_BUILD_JOBS%
if errorlevel 1 goto :failed

if not exist "build\windows-release\bin\venture.exe" (
    echo ERROR: venture.exe was not produced.
    goto :failed
)

echo.
echo [4/4] Ensure NSIS is installed for the Windows installer...
set "NSIS_DIR="
for %%D in ("%ProgramFiles(x86)%\NSIS" "%ProgramFiles%\NSIS" "%LOCALAPPDATA%\Programs\NSIS") do (
    if exist "%%~D\makensis.exe" set "NSIS_DIR=%%~D"
)
if not defined NSIS_DIR (
    where winget >nul 2>nul
    if errorlevel 1 (
        echo ERROR: NSIS is missing and WinGet is unavailable.
        echo Install NSIS from https://nsis.sourceforge.io/Download then run this file again.
        goto :failed
    )
    echo NSIS is missing. Installing it with WinGet...
    winget install --id NSIS.NSIS --exact --silent --accept-package-agreements --accept-source-agreements
    if errorlevel 1 goto :failed
    for %%D in ("%ProgramFiles(x86)%\NSIS" "%ProgramFiles%\NSIS" "%LOCALAPPDATA%\Programs\NSIS") do (
        if exist "%%~D\makensis.exe" set "NSIS_DIR=%%~D"
    )
)
if not defined NSIS_DIR (
    echo ERROR: NSIS was installed but makensis.exe could not be located.
    goto :failed
)
set "PATH=%NSIS_DIR%;%PATH%"

echo.
echo [5/5] Create portable ZIP and Windows installer...
".deps\cmake\bin\cmake.exe" --build --preset windows-release --target package-windows --parallel %VENTURE_BUILD_JOBS%
if errorlevel 1 goto :failed

echo.
echo ============================================================
echo  BUILD AND PACKAGE COMPLETED
echo ============================================================
echo  Executable: %ROOT%build\windows-release\bin\venture.exe
echo  Packages:   %ROOT%dist
echo.
if exist "dist\Venture-windows64.zip" echo  Portable:   dist\Venture-windows64.zip
if exist "dist\Venture-windows64-setup.exe" echo  Installer:  dist\Venture-windows64-setup.exe
echo.
pause
exit /b 0

:failed
echo.
echo BUILD FAILED.
echo Review the first error printed above. Existing .deps and shared caches are kept.
echo.
pause
exit /b 1
