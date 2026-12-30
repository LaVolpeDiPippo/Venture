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
    where py >nul 2>nul
    if errorlevel 1 (
        echo ERROR: Python 3.11 or newer was not found.
        goto :failed
    )
    set "PYTHON=py -3.11"
)

%PYTHON% -c "import sys; raise SystemExit(0 if sys.version_info >= (3,11) else 1)"
if errorlevel 1 (
    echo ERROR: Venture build requires Python 3.11 or newer.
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
echo [1/4] Provision pinned toolchains, JDK, ANGLE and verified FFmpeg...
%PYTHON% tools\bootstrap.py --jdk --angle
if errorlevel 1 goto :failed

if not exist ".deps\cmake\bin\cmake.exe" (
    echo ERROR: CMake was not provisioned.
    goto :failed
)

echo.
echo [2/4] Configure Windows Release...
".deps\cmake\bin\cmake.exe" --preset windows-release -DVENTURE_BUILD_TESTS=OFF
if errorlevel 1 goto :failed

echo.
echo [3/4] Compile Venture...
".deps\cmake\bin\cmake.exe" --build --preset windows-release --parallel %VENTURE_BUILD_JOBS%
if errorlevel 1 goto :failed

if not exist "build\windows-release\bin\venture.exe" (
    echo ERROR: venture.exe was not produced.
    goto :failed
)

echo.
echo [4/4] Create portable ZIP and Windows installer...
".deps\cmake\bin\cmake.exe" --build --preset windows-release --target package-release --parallel %VENTURE_BUILD_JOBS%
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
set "RESULT=%ERRORLEVEL%"
if "%RESULT%"=="0" set "RESULT=1"
echo.
echo BUILD FAILED (exit code %RESULT%).
echo Review the first error printed above. Existing .deps and shared caches are kept.
echo.
pause
exit /b %RESULT%
