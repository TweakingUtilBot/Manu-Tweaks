@echo off
title BCDEdit Performance Profile
color 0A

:: ================== ADMIN CHECK ==================
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo This script must be run as Administrator.
    pause
    exit /b
)

cls

:: ============================================================
:: BCDEdit Performance Profile
:: ------------------------------------------------------------
:: This script applies or reverts safe BCDEdit settings that:
:: - Reduce system timer latency
:: - Improve CPU timing synchronization
:: - Avoid HPET performance penalties
:: - Disable Hyper-V overhead (if not used)
:: - Ensure no kernel debugging or legacy EMS is active
::
:: These tweaks focus on latency consistency and responsiveness,
:: NOT unsafe memory or CPU modifications.
:: ============================================================

echo ==================================================
echo   BCDEdit Performance Profile
echo ==================================================
echo.
echo This script uses official Windows BCDEdit commands
echo to apply optional boot-time performance settings.
echo.
echo All changes are reversible using the built-in
echo revert option.
echo.
echo NOTE: Hyper-V and virtualization features will be disabled.
echo.
echo A system reboot is required for changes to apply.
echo ==================================================
echo.

echo 1 - Apply performance settings
echo 2 - Revert to Windows defaults
echo.
set /p choice=Select an option (1 or 2): 

if "%choice%"=="1" goto APPLY
if "%choice%"=="2" goto REVERT

echo.
echo Invalid choice.
pause
exit /b

:APPLY
echo.
echo Applying performance BCDEdit settings...
echo.

bcdedit /set disabledynamictick yes
bcdedit /set tscsyncpolicy Enhanced
bcdedit /set useplatformclock false
bcdedit /set hypervisorlaunchtype off
bcdedit /debug off
bcdedit /ems off

echo.
echo Performance profile applied successfully.
echo A reboot is REQUIRED for changes to take effect.
echo.
pause
exit /b

:REVERT
echo.
echo Reverting BCDEdit settings to defaults...
echo.

bcdedit /deletevalue disabledynamictick
bcdedit /deletevalue tscsyncpolicy
bcdedit /deletevalue useplatformclock
bcdedit /set hypervisorlaunchtype auto
bcdedit /deletevalue debug
bcdedit /deletevalue ems

echo.
echo Settings reverted to Windows defaults.
echo A reboot is REQUIRED for changes to take effect.
echo.
pause
exit /b
