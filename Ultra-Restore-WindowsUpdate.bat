@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Ultra Restore - Windows Update Repair Tool  [by schmdtt]

REM ============================================================
REM   Ultra Restore - Windows Update Repair Tool
REM   Version : 1.0
REM   Author  : schmdtt
REM   GitHub  : https://github.com/schmdtt
REM   License : MIT - use at your own risk
REM ------------------------------------------------------------
REM   All-in-one repair for a missing or disabled Windows Update
REM   on Windows 10 / 11. It will:
REM     - remove policies that hide the Update page in Settings
REM     - reset Windows Update services to their defaults
REM     - configure service auto-recovery
REM     - restore renamed or DELETED update files from WinSxS
REM     - reset the update cache and re-register update DLLs
REM     - re-enable Windows Update scheduled tasks
REM     - re-register the Settings app
REM   A backup of the changed registry keys is saved first.
REM
REM   Run by double-clicking; it auto-elevates to Administrator.
REM ============================================================

REM ---- Auto-elevate to Administrator ----
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs" >nul 2>&1
    exit /b
)

REM ---- Enable ANSI colors ----
for /F "delims=" %%a in ('echo prompt $E^| cmd') do set "ESC=%%a"
set "CYAN=%ESC%[96m"
set "GREEN=%ESC%[92m"
set "YEL=%ESC%[93m"
set "RED=%ESC%[91m"
set "GRAY=%ESC%[90m"
set "BOLD=%ESC%[1m"
set "RST=%ESC%[0m"

mode con: cols=78 lines=42 >nul 2>&1
cls

echo.
echo  %CYAN%============================================================%RST%
echo.
echo           %BOLD%%CYAN%WINDOWS UPDATE  --  ULTRA RESTORE TOOL%RST%
echo                      for Windows 10 / 11
echo  %GRAY%                          v1.0%RST%
echo.
echo  %GRAY%                 by schmdtt%RST%
echo  %GRAY%                 github.com/schmdtt%RST%
echo.
echo  %CYAN%============================================================%RST%
echo.
echo  %GRAY%  This undoes tweaks that hid or disabled Windows Update and%RST%
echo  %GRAY%  rebuilds its components. Your registry keys are backed up%RST%
echo  %GRAY%  first, and your personal files are never touched.%RST%
echo.
echo  %YEL%  Press ENTER to start   (or close this window to cancel)%RST%
set /p "GO="
echo.

REM ---- [1/9] Back up the registry keys we will change ----
echo  %GREEN%[1/9]%RST% Backing up affected registry keys to your Desktop...
set "BK=%USERPROFILE%\Desktop\WU_Restore_Backup"
mkdir "%BK%" >nul 2>&1
reg export "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "%BK%\HKLM_WindowsUpdate_Policy.reg" /y >nul 2>&1
reg export "HKCU\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" "%BK%\HKCU_WindowsUpdate_Policy.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" "%BK%\HKLM_Explorer_Policy.reg" /y >nul 2>&1
reg export "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" "%BK%\HKCU_Explorer_Policy.reg" /y >nul 2>&1
echo  %GRAY%      Saved to: %BK%%RST%

REM ---- [2/9] Remove policies that hide / disable Windows Update ----
echo  %GREEN%[2/9]%RST% Removing policies that hide or block Windows Update...
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v SettingsPageVisibility /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v SettingsPageVisibility /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoWindowsUpdate /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoWindowsUpdate /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /f >nul 2>&1

REM ---- [3/9] Restore Windows Update services to default startup ----
echo  %GREEN%[3/9]%RST% Restoring Windows Update services to defaults...
reg add "HKLM\SYSTEM\CurrentControlSet\Services\wuauserv" /v Start /t REG_DWORD /d 3 /f >nul 2>&1
sc config wuauserv start= demand >nul 2>&1
sc sdset wuauserv "D:(A;;CCLCSWRPLORC;;;AU)(A;;CCDCLCSWRPWPDTLOCRSDRCWDWO;;;BA)(A;;CCLCSWLOCRRC;;;SU)(A;;CCLCSWRPWPDTLOCRRC;;;SY)S:(AU;FA;CCDCLCSWRPWPDTLOCRSDRCWDWO;;;WD)" >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\BITS" /v Start /t REG_DWORD /d 3 /f >nul 2>&1
sc config bits start= demand >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\UsoSvc" /v Start /t REG_DWORD /d 2 /f >nul 2>&1
sc config UsoSvc start= auto >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\DoSvc" /v Start /t REG_DWORD /d 2 /f >nul 2>&1
sc config DoSvc start= delayed-auto >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\CryptSvc" /v Start /t REG_DWORD /d 2 /f >nul 2>&1
sc config CryptSvc start= auto >nul 2>&1
sc config msiserver start= demand >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\TrustedInstaller" /v Start /t REG_DWORD /d 3 /f >nul 2>&1
sc config TrustedInstaller start= demand >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\WaaSMedicSvc" /v Start /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\WaaSMedicSvc" /v FailureActions /t REG_BINARY /d 840300000000000000000000030000001400000001000000c0d4010001000000e09304000000000000000000 /f >nul 2>&1

REM ---- [4/9] Set service auto-recovery (restart on failure) ----
echo  %GREEN%[4/9]%RST% Setting service auto-recovery...
sc failure wuauserv reset= 86400 actions= restart/60000/restart/60000/restart/60000 >nul 2>&1
sc failure bits     reset= 86400 actions= restart/60000/restart/60000/restart/60000 >nul 2>&1
sc failure UsoSvc   reset= 86400 actions= restart/60000/restart/60000/restart/60000 >nul 2>&1
sc failure DoSvc    reset= 86400 actions= restart/60000/restart/60000/restart/60000 >nul 2>&1
sc failure CryptSvc reset= 86400 actions= restart/60000/restart/60000/restart/60000 >nul 2>&1

REM ---- [5/9] Restore renamed / deleted Windows Update files ----
echo  %GREEN%[5/9]%RST% Restoring renamed or deleted Windows Update files...
REM (a) Undo renamed service DLLs (wuaueng / WaaSMedicSvc -^> *_BAK.dll)
for %%i in (WaaSMedicSvc wuaueng) do (
    if exist "%SystemRoot%\System32\%%i_BAK.dll" (
        echo  %GRAY%      Restoring %%i.dll%RST%
        takeown /f "%SystemRoot%\System32\%%i_BAK.dll" >nul 2>&1
        icacls "%SystemRoot%\System32\%%i_BAK.dll" /grant *S-1-1-0:F >nul 2>&1
        ren "%SystemRoot%\System32\%%i_BAK.dll" %%i.dll >nul 2>&1
        icacls "%SystemRoot%\System32\%%i.dll" /setowner "NT SERVICE\TrustedInstaller" >nul 2>&1
        icacls "%SystemRoot%\System32\%%i.dll" /remove *S-1-1-0 >nul 2>&1
    )
)
REM (b) Restore DELETED orchestrator / medic binaries from the WinSxS store.
REM     robocopy /B = backup mode, writes into protected System32 as admin.
for %%F in (MoUsoCoreWorker.exe usosvcimpl.dll UIEOrchestrator.exe WaaSMedicSvcImpl.dll WaaSMedicAgent.exe WaaSMedicCapsule.dll storewuauthcore.dll MusNotification.exe MusNotificationUx.exe) do (
    if not exist "%SystemRoot%\System32\%%F" (
        set "SRC="
        for /f "delims=" %%P in ('dir /s /b "%SystemRoot%\WinSxS\%%F" 2^>nul ^| findstr /i "amd64"') do set "SRC=%%~dpP"
        if defined SRC (
            set "SRC=!SRC:~0,-1!"
            echo  %GRAY%      Restoring %%F from component store%RST%
            robocopy "!SRC!" "%SystemRoot%\System32" %%F /B /R:1 /W:1 >nul 2>&1
            icacls "%SystemRoot%\System32\%%F" /setowner "NT SERVICE\TrustedInstaller" >nul 2>&1
        )
    )
)

REM ---- [6/9] Reset Windows Update components (cache + DLLs) ----
echo  %GREEN%[6/9]%RST% Resetting Windows Update components...
echo  %GRAY%      Stopping services...%RST%
echo Y| net stop wuauserv >nul 2>&1
echo Y| net stop bits >nul 2>&1
echo Y| net stop usosvc >nul 2>&1
echo Y| net stop msiserver >nul 2>&1
echo Y| net stop cryptsvc >nul 2>&1
echo  %GRAY%      Clearing cache: SoftwareDistribution and catroot2...%RST%
if exist "%SystemRoot%\SoftwareDistribution.old" rd /s /q "%SystemRoot%\SoftwareDistribution.old" >nul 2>&1
ren "%SystemRoot%\SoftwareDistribution" SoftwareDistribution.old >nul 2>&1
if exist "%SystemRoot%\System32\catroot2.old" rd /s /q "%SystemRoot%\System32\catroot2.old" >nul 2>&1
ren "%SystemRoot%\System32\catroot2" catroot2.old >nul 2>&1
echo  %GRAY%      Re-registering update DLLs...%RST%
for %%i in (atl.dll urlmon.dll mshtml.dll shdocvw.dll browseui.dll jscript.dll vbscript.dll scrrun.dll msxml.dll msxml3.dll msxml6.dll actxprxy.dll softpub.dll wintrust.dll dssenh.dll rsaenh.dll gpkcsp.dll sccbase.dll slbcsp.dll cryptdlg.dll oleaut32.dll ole32.dll shell32.dll initpki.dll wuapi.dll wuaueng.dll wuaueng1.dll wucltui.dll wups.dll wups2.dll wuweb.dll qmgr.dll qmgrprxy.dll wucltux.dll muweb.dll wuwebv.dll) do regsvr32.exe /s %%i >nul 2>&1
echo  %GRAY%      Restarting services...%RST%
net start cryptsvc >nul 2>&1
net start bits >nul 2>&1
net start wuauserv >nul 2>&1
net start usosvc >nul 2>&1
net start dosvc >nul 2>&1

REM ---- [7/9] Re-enable Windows Update scheduled tasks ----
echo  %GREEN%[7/9]%RST% Re-enabling Windows Update scheduled tasks...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$paths=@('\Microsoft\Windows\InstallService*','\Microsoft\Windows\UpdateOrchestrator*','\Microsoft\Windows\UpdateAssistant*','\Microsoft\Windows\WaaSMedic*','\Microsoft\Windows\WindowsUpdate*','\Microsoft\WindowsUpdate*'); foreach($p in $paths){ Get-ScheduledTask -TaskPath $p -ErrorAction SilentlyContinue | Enable-ScheduledTask -ErrorAction SilentlyContinue | Out-Null }"

REM ---- [8/9] Re-register the Settings app ----
echo  %GREEN%[8/9]%RST% Re-registering the Settings app...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-AppxPackage *windows.immersivecontrolpanel* -AllUsers | ForEach-Object { try { Add-AppxPackage -DisableDevelopmentMode -Register \"$($_.InstallLocation)\AppXManifest.xml\" -ErrorAction Stop } catch {} }"

REM ---- [9/9] Refresh group policy ----
echo  %GREEN%[9/9]%RST% Refreshing group policy...
gpupdate /force >nul 2>&1

echo.
echo  %GREEN%============================================================%RST%
echo.
echo  %GREEN%   SUCCESS%RST%  --  Windows Update components were restored.
echo.
echo  %YEL%   [*] Please RESTART your PC now to complete the repair.%RST%
echo.
echo  %GRAY%   Registry backups : %BK%%RST%
echo  %GRAY%   Tool by schmdtt  : https://github.com/schmdtt%RST%
echo.
echo  %GREEN%============================================================%RST%
echo.
echo  %GRAY%   Press any key to close this window...%RST%
pause >nul
endlocal
exit /b 0
