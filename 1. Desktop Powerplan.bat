@echo off
title Clean Performance Gaming Power Plan
color 0A

:: ============================================================
:: Clean Performance Gaming Power Plan
:: GUID-based (fully compatible)
:: Safe | Auditable | No security mitigations disabled
:: ============================================================

:: Admin check
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Please run this script as Administrator.
    pause
    exit /b
)

echo.
echo ============================================
echo   Creating Clean Performance Gaming Plan
echo ============================================
echo.

:: Duplicate High Performance
for /f "tokens=4" %%i in ('powercfg -duplicatescheme SCHEME_MIN') do set PLAN_GUID=%%i

:: Rename plan
powercfg -changename %PLAN_GUID% "Precision Performance" "Low-latency, consistent gaming power plan"

:: ============================================================
:: CPU SETTINGS
:: ============================================================

:: Processor subgroup
set SUB_PROCESSOR=54533251-82be-4824-96c1-47b60b740d00

:: Minimum processor state = 50% (laptop safe, desktop fast)
powercfg -setacvalueindex %PLAN_GUID% %SUB_PROCESSOR% 893dee8e-2bef-41e0-89c6-b55d0929964c 50

:: Maximum processor state = 100%
powercfg -setacvalueindex %PLAN_GUID% %SUB_PROCESSOR% bc5038f7-23e0-4960-96da-33abaf5935ec 100

:: Disable core parking (100% cores available)
powercfg -setacvalueindex %PLAN_GUID% %SUB_PROCESSOR% 0cc5b647-c1df-4637-891a-dec35c318583 100

:: ============================================================
:: PCIe / GPU STABILITY
:: ============================================================

:: PCI Express subgroup
set SUB_PCIE=501a4d13-42af-4429-9fd1-a8218c268e20

:: ASPM Off (prevents GPU power-state stutter)
powercfg -setacvalueindex %PLAN_GUID% %SUB_PCIE% ee12f906-d277-404b-b6da-e5fa1a576df5 0

:: ============================================================
:: USB INPUT STABILITY
:: ============================================================

:: USB subgroup
set SUB_USB=2a737441-1930-4402-8d77-b2bebba308a3

:: Disable USB selective suspend
powercfg -setacvalueindex %PLAN_GUID% %SUB_USB% 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0

:: ============================================================
:: STORAGE LATENCY
:: ============================================================

:: Disk subgroup
set SUB_DISK=0012ee47-9041-4b5d-9b77-535fba8b1442

:: Disable disk idle timeout
powercfg -setacvalueindex %PLAN_GUID% %SUB_DISK% 6738e2c4-e8a5-4a42-b16a-e040e769756e 0

:: ============================================================
:: ACTIVATE PLAN
:: ============================================================

powercfg -setactive %PLAN_GUID%

echo.
echo ============================================
echo   Clean Performance Gaming Plan Installed
echo ============================================
echo.
echo Plan Name: Precision Performance
echo.
echo NOTES:
echo - Desktop users with strong cooling can set
echo   Minimum CPU State to 100%% for max consistency
echo - Laptop users should keep 50%% for thermals
echo.
echo Reboot is recommended for best results.
echo.
pause
exit /b
