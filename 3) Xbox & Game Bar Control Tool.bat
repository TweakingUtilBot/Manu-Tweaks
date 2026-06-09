@echo off
title Xbox / Game Bar / Game DVR Control Script

:: =====================================================
:: ADMIN CHECK
:: =====================================================
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: This script must be run as Administrator.
    echo Right-click the file and choose "Run as administrator".
    pause
    exit /b
)

:: =====================================================
:: WARNING BANNER
:: =====================================================
cls
echo ==========================================================
echo    ! WARNING READ CAREFULLY BEFORE CONTINUING !
echo ==========================================================
echo.
echo OPTION 1 WILL BREAK:
echo  - Xbox Game Bar
echo  - Xbox Game Pass games
echo  - Microsoft Store games
echo  - Minecraft for Windows (Store version)
echo  - Roblox Microsoft Store version
echo.
echo STILL WORKS:
echo  - Steam / Epic / GOG games
echo  - Minecraft Java Edition
echo  - Roblox (website / launcher)
echo.
echo CHANGES ARE REVERSIBLE, BUT:
echo  - Gaming Services must be manually reinstalled
echo  - A reboot is REQUIRED
echo ==========================================================
echo.
pause

:: =====================================================
:: MENU
:: =====================================================
:MENU
cls
echo ==========================================================
echo   XBOX / GAME BAR / GAME DVR MANAGEMENT MENU
echo ==========================================================
echo.
echo [1] HARDEN / REMOVE (Extreme de-Xbox)
echo [2] REMOVE GAME BAR ONLY (Safe / Recommended)
echo [3] FULL RESTORE (Re-enable everything)
echo [4] FIX / REINSTALL MISSING COMPONENTS
echo [5] EXIT
echo.
set /p choice=Select an option (1-5):

if "%choice%"=="1" goto HARDEN
if "%choice%"=="2" goto GAMEBAR_ONLY
if "%choice%"=="3" goto RESTORE
if "%choice%"=="4" goto FIX
if "%choice%"=="5" exit
goto MENU

:: =====================================================
:: OPTION 1 — HARDEN / REMOVE (EXTREME)
:: =====================================================
:HARDEN
cls
echo YOU SELECTED: HARDEN / REMOVE (EXTREME)
echo.
echo This will REMOVE Xbox apps, Game Bar, Gaming Services,
echo disable services, tasks, and prevent reinstall.
echo.
set /p confirm=Type YES to continue:
if /I not "%confirm%"=="YES" goto MENU

echo Removing Xbox apps (All Users)...
powershell -command "Get-AppxPackage -AllUsers *Xbox* | Remove-AppxPackage -AllUsers"

echo Removing provisioned Xbox packages...
powershell -command "Get-AppxProvisionedPackage -Online | Where-Object {$_.DisplayName -like '*Xbox*'} | Remove-AppxProvisionedPackage -Online"

echo Removing Gaming Services...
powershell -command "Get-AppxPackage -AllUsers Microsoft.GamingServices | Remove-AppxPackage -AllUsers"
powershell -command "Get-AppxProvisionedPackage -Online | Where-Object {$_.DisplayName -eq 'Microsoft.GamingServices'} | Remove-AppxProvisionedPackage -Online"

echo Disabling Game DVR / Game Bar / Game Mode...
REG ADD "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" /v AppCaptureEnabled /t REG_DWORD /d 0 /f
REG ADD "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f
REG ADD "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /t REG_DWORD /d 0 /f

echo Disabling Xbox services...
for %%S in (XblAuthManager XblGameSave XboxNetApiSvc XboxGipSvc) do (
    sc stop %%S >nul 2>&1
    sc config %%S start=disabled >nul 2>&1
)

echo Removing Xbox scheduled tasks...
powershell -command "Get-ScheduledTask | Where-Object {$_.TaskName -like '*Xbox*'} | Unregister-ScheduledTask -Confirm:$false"

echo Blocking Microsoft Store auto reinstall...
REG ADD "HKLM\SOFTWARE\Policies\Microsoft\WindowsStore" /v AutoDownload /t REG_DWORD /d 2 /f

echo.
echo HARDEN COMPLETE — REBOOT REQUIRED
pause
goto MENU

:: =====================================================
:: OPTION 2 — REMOVE GAME BAR ONLY (SAFE)
:: =====================================================
:GAMEBAR_ONLY
cls
echo YOU SELECTED: REMOVE GAME BAR ONLY
echo.
echo This will remove the Xbox Game Bar overlay
echo and disable background recording.
echo.
echo It will NOT affect:
echo  - Game Pass
echo  - Microsoft Store games
echo  - Gaming Services
echo  - Xbox services
echo.
set /p confirm=Type YES to continue:
if /I not "%confirm%"=="YES" goto MENU

echo Removing Xbox Game Bar...
powershell -command "Get-AppxPackage -AllUsers Microsoft.XboxGamingOverlay | Remove-AppxPackage -AllUsers"

echo Disabling Game DVR...
REG ADD "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR" /v AppCaptureEnabled /t REG_DWORD /d 0 /f
REG ADD "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f
REG ADD "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /t REG_DWORD /d 0 /f

echo.
echo GAME BAR REMOVED — REBOOT RECOMMENDED
pause
goto MENU

:: =====================================================
:: OPTION 3 — FULL RESTORE
:: =====================================================
:RESTORE
cls
echo YOU SELECTED: FULL RESTORE
echo.
set /p confirm=Type YES to continue:
if /I not "%confirm%"=="YES" goto MENU

echo Restoring registry policies...
REG DELETE "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /f >nul 2>&1
REG DELETE "HKLM\SOFTWARE\Policies\Microsoft\WindowsStore" /f >nul 2>&1

echo Re-enabling Xbox services...
for %%S in (XblAuthManager XblGameSave XboxNetApiSvc XboxGipSvc) do (
    sc config %%S start=demand >nul 2>&1
    sc start %%S >nul 2>&1
)

echo.
echo RESTORE COMPLETE
echo Xbox apps may need reinstalling via Microsoft Store.
pause
goto MENU

:: =====================================================
:: OPTION 4 — FIX / REINSTALL
:: =====================================================
:FIX
cls
echo FIX / REINSTALL MISSING COMPONENTS
echo.
pause

powershell -command "start ms-windows-store://pdp/?productid=9MWPM2CQNLHN"
powershell -command "start ms-windows-store://pdp/?productid=9NZKPSTSNW4P"
powershell -command "start ms-windows-store://pdp/?productid=9WZDNCRD1HKW"

echo.
echo STORE PAGES OPENED — INSTALL THEN REBOOT
pause
goto MENU
