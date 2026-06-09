@echo off
title "Safe Modern Performance and RAM Toolkit"
pushd "%~dp0" || (
    echo Failed to access script directory.
    pause
    exit /b
)

:: =====================================================
:: ADMIN CHECK
:: =====================================================
net session >nul 2>&1 || (
    echo Please run this script as Administrator.
    pause
    exit /b
)

:: =====================================================
:: MENU
:: =====================================================
:MENU
cls
echo ===============================================
echo   SAFE MODERN PERFORMANCE AND RAM TOOLKIT
echo ===============================================
echo 1) Apply Performance and RAM Tweaks
echo 2) Restore Default Settings
echo 3) Exit
echo ===============================================
echo.
set "choice="
set /p choice=Select an option (1-3): 

if not defined choice goto MENU
if "%choice%"=="1" goto APPLY
if "%choice%"=="2" goto RESTORE
if "%choice%"=="3" exit
goto MENU

:: =====================================================
:: APPLY TWEAKS
:: =====================================================
:APPLY
cls
echo Applying safe performance and RAM tweaks...
echo.

:: =====================================================
:: OS DETECTION (CORRECT FOR WIN 10 / 11)
:: =====================================================
for /f %%A in (
 'powershell -command "(Get-CimInstance Win32_OperatingSystem).BuildNumber"'
) do set BUILD=%%A

if %BUILD% GEQ 22000 (
    set OSVER=11
) else (
    set OSVER=10
)

:: =====================================================
:: DRIVE TYPE DETECTION (SSD vs HDD)
:: =====================================================
set DRIVE_TYPE=HDD
for /f %%A in (
 'powershell -command "(Get-PhysicalDisk | Where-Object MediaType -eq ''SSD'').Count"'
) do (
    if %%A GTR 0 set DRIVE_TYPE=SSD
)

:: =====================================================
:: RAM DETECTION (MB)
:: =====================================================
for /f %%A in (
 'powershell -command "[math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1MB)"'
) do set RAM=%%A

echo OS Version  : Windows %OSVER%
echo Drive Type : %DRIVE_TYPE%
echo Total RAM  : %RAM% MB
echo.

:: =====================================================
:: 1. SYSMAN / SUPERFETCH
:: =====================================================
echo [1/7] Configuring SysMain...

if "%OSVER%"=="10" (
    if "%DRIVE_TYPE%"=="HDD" (
        echo Windows 10 and HDD detected - Disabling SysMain
        sc config "SysMain" start= disabled >nul
        net stop "SysMain" >nul
    ) else (
        echo Windows 10 and SSD detected - Enabling SysMain
        sc config "SysMain" start= auto >nul
        net start "SysMain" >nul
    )
) else (
    echo Windows 11 detected - Enabling SysMain
    sc config "SysMain" start= auto >nul
    net start "SysMain" >nul
)

:: =====================================================
:: 2. MEMORY COMPRESSION
:: =====================================================
echo [2/7] Configuring Memory Compression...

if %RAM% GEQ 16384 (
    echo 16GB or more RAM detected - Disabling Memory Compression
    powershell -command "Disable-MMAgent -MemoryCompression" >nul
) else (
    echo Less than 16GB RAM detected - Enabling Memory Compression
    powershell -command "Enable-MMAgent -MemoryCompression" >nul
)

:: =====================================================
:: 3. BACKGROUND APPS
:: =====================================================
echo [3/7] Disabling unnecessary background apps...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" ^
 /v GlobalUserDisabled /t REG_DWORD /d 1 /f >nul

:: =====================================================
:: 4. TELEMETRY
:: =====================================================
echo [4/7] Reducing telemetry memory usage...
sc config "DiagTrack" start= disabled >nul
net stop "DiagTrack" >nul 2>&1

:: =====================================================
:: 5. FAST STARTUP
:: =====================================================
echo [5/7] Disabling Fast Startup...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" ^
 /v HiberbootEnabled /t REG_DWORD /d 0 /f >nul

:: =====================================================
:: 6. PAGEFILE SAFETY
:: =====================================================
echo [6/7] Ensuring pagefile is system-managed...
wmic computersystem where name="%computername%" set AutomaticManagedPagefile=True >nul

:: =====================================================
:: 7. KERNEL MEMORY
:: =====================================================
echo [7/7] Applying safe kernel memory settings...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" ^
 /v LargeSystemCache /t REG_DWORD /d 0 /f >nul

echo.
echo ===============================================
echo   PERFORMANCE AND RAM TWEAKS APPLIED SUCCESSFULLY
echo   Restart recommended for full effect
echo ===============================================
pause
goto MENU

:: =====================================================
:: RESTORE DEFAULTS
:: =====================================================
:RESTORE
cls
echo Restoring all settings to Windows defaults...
echo.

:: =====================================================
:: RESTORE SYSMAN
:: =====================================================
echo Restoring SysMain defaults...
sc config "SysMain" start= auto >nul
net start "SysMain" >nul

:: =====================================================
:: RESTORE MEMORY COMPRESSION
:: =====================================================
echo Restoring Memory Compression...
powershell -command "Enable-MMAgent -MemoryCompression" >nul

:: =====================================================
:: RESTORE BACKGROUND APPS
:: =====================================================
echo Restoring background apps...
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" ^
 /v GlobalUserDisabled /f >nul 2>&1

:: =====================================================
:: RESTORE TELEMETRY
:: =====================================================
echo Restoring telemetry service...
sc config "DiagTrack" start= manual >nul
net start "DiagTrack" >nul

:: =====================================================
:: RESTORE FAST STARTUP
:: =====================================================
echo Restoring Fast Startup...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" ^
 /v HiberbootEnabled /t REG_DWORD /d 1 /f >nul

:: =====================================================
:: RESTORE PAGEFILE
:: =====================================================
echo Restoring pagefile management...
wmic computersystem where name="%computername%" set AutomaticManagedPagefile=True >nul

:: =====================================================
:: RESTORE KERNEL MEMORY
:: =====================================================
echo Restoring kernel memory defaults...
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" ^
 /v LargeSystemCache /f >nul 2>&1

echo.
echo ===============================================
echo   DEFAULT SETTINGS RESTORED SUCCESSFULLY
echo   Restart recommended
echo ===============================================
pause
goto MENU
