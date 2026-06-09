:: --- Auto-elevate to Administrator ---
@echo off
:: Check for admin rights
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Elevating to administrator...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)


echo ==============================
echo  Applying System Tweaks...
echo ==============================

:: -------------------------------
:: USB Selective Suspend (optional)
:: -------------------------------
reg add "HKLM\SYSTEM\CurrentControlSet\Services\USB" /v DisableSelectiveSuspend /t REG_DWORD /d 1 /f

:: -------------------------------
:: Safe BCDEDIT Tweaks
:: (Removed nx AlwaysOff + disabledynamictick)
:: -------------------------------
echo Cleaning BCDEDIT values...

bcdedit /deletevalue useplatformclock >nul 2>&1
bcdedit /deletevalue useplatformtick >nul 2>&1

echo BCDEDIT cleaned successfully.

echo.
echo ==============================
echo     Optimization Complete
echo ==============================
pause
exit
