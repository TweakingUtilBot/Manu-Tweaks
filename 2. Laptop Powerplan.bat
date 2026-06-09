@echo off
title Clean Performance Gaming Power Plan – Laptop Edition
color 0A

:: ============================================================
:: Clean Performance Gaming Power Plan – Laptop Edition
:: GUID-based (fully compatible)
:: Safe | Auditable | Laptop-friendly settings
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
echo   Creating Laptop-Safe Gaming Power Plan
echo ============================================
echo.

:: Duplicate Balanced (safer for laptops)
for /f "tokens=4" %%i in ('powercfg -duplicatescheme SCHEME_BALANCED') do set PLAN_GUID=%%i

:: Rename plan
powercfg -changename %PLAN_GUID% "Precision Performance Laptop" "Low-latency, thermally safe gaming plan"

:: ============================================================
:: CPU SETTINGS
:: ============================================================

:: Processor subgroup
set SUB_PROCESSOR=54533251-82be-4824-96c1-47b60b740d00

:: Minimum processor state = 30% (laptop safe)
powercfg -setacvalueindex %PLAN_GUID% %SUB_PROCESSOR% 893dee8e-2bef-41e0-89c6-b55d0929964c 30

:: Maximum processor state = 100%
powercfg -setacvalueindex %PLAN_GUID% %SUB_PROCESSOR% bc5038f7-23e0-4960-96da-33abaf5935ec 100

:: Disable core parking (keep cores available, but safer for laptops)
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
echo   Laptop-Safe Gaming Plan Installed
echo ============================================
echo.
echo Plan Name: Precision Performance Laptop
echo.
echo NOTES:
echo - Minimum CPU state set to 30%% for safe thermals
echo - Maximum CPU state 100%% for responsiveness
echo - Reboot is recommended for best results
echo.
pause
exit /b
