@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"

title Microsoft Runtime Web Installer

echo ==========================================
echo Microsoft Runtime Web Installer
echo VC++ AIO + VC++ 2015-2022 + .NET 8.0.8
echo ==========================================
echo.

REM ===== Detect architecture =====
set IS_X64=0
if /i "%PROCESSOR_ARCHITECTURE%"=="AMD64" set IS_X64=1
if /i "%PROCESSOR_ARCHITEW6432%"=="AMD64" set IS_X64=1

REM ===== Directories =====
set "BASE_DIR=%~dp0"
set "TEMP_DIR=%BASE_DIR%runtime_temp"

if not exist "%TEMP_DIR%" mkdir "%TEMP_DIR%"

REM ===== Files =====
set "AIO_EXE=%TEMP_DIR%\VisualCppRedist_AIO_x86_x64.exe"
set "VC_X86=%TEMP_DIR%\vc_redist.x86.exe"
set "VC_X64=%TEMP_DIR%\vc_redist.x64.exe"
set "DOTNET=%TEMP_DIR%\windowsdesktop-runtime-8.0.8-win-x64.exe"

REM ===== Download VC++ AIO (GitHub -> GitLab mirror) =====
if not exist "%AIO_EXE%" (
    echo Downloading VC++ AIO v0.102.0...
    powershell -NoProfile -ExecutionPolicy Bypass ^
      -Command "Try { Invoke-WebRequest 'https://github.com/abbodi1406/vcredist/releases/download/v0.102.0/VisualCppRedist_AIO_x86_x64.exe' -OutFile '%AIO_EXE%' } Catch { Invoke-WebRequest 'https://gitlab.com/-/project/76069787/uploads/970122d287d9221283ae5615fb9ad1ff/VisualCppRedist_AIO_x86_x64.exe' -OutFile '%AIO_EXE%' }"
)

REM ===== Download VC++ 2015–2022 =====
if not exist "%VC_X86%" (
    echo Downloading VC++ 2015-2022 x86...
    powershell -NoProfile -ExecutionPolicy Bypass ^
      -Command "Invoke-WebRequest 'https://aka.ms/vs/17/release/vc_redist.x86.exe' -OutFile '%VC_X86%'"
)

if "%IS_X64%"=="1" if not exist "%VC_X64%" (
    echo Downloading VC++ 2015-2022 x64...
    powershell -NoProfile -ExecutionPolicy Bypass ^
      -Command "Invoke-WebRequest 'https://aka.ms/vs/17/release/vc_redist.x64.exe' -OutFile '%VC_X64%'"
)

REM ===== Download .NET Desktop Runtime 8.0.8 =====
if "%IS_X64%"=="1" if not exist "%DOTNET%" (
    echo Downloading .NET Desktop Runtime 8.0.8 x64...
    powershell -NoProfile -ExecutionPolicy Bypass ^
      -Command "Invoke-WebRequest 'https://download.visualstudio.microsoft.com/download/pr/907765b0-2bf8-494e-93aa-5ef9553c5d68/a9308dc010617e6716c0e6abd53b05ce/windowsdesktop-runtime-8.0.8-win-x64.exe' -OutFile '%DOTNET%'"
)

echo.
echo Installing runtimes...
echo.

REM ===== Install VC++ AIO =====
"%AIO_EXE%" /y

REM ===== Install VC++ 2015–2022 =====
"%VC_X86%" /install /quiet /norestart
if "%IS_X64%"=="1" "%VC_X64%" /install /quiet /norestart

REM ===== Install .NET Runtime =====
if "%IS_X64%"=="1" "%DOTNET%" /install /quiet /norestart

echo.
echo Cleaning up...
rmdir /s /q "%TEMP_DIR%" >nul 2>&1

echo.
echo ==========================================
echo Installation complete.
echo A system restart may be recommended.
echo ==========================================
pause
exit
