@echo off
setlocal enabledelayedexpansion

:: ================================
:: CHECK ADMIN
:: ================================
net session >nul 2>&1
if %errorlevel% neq 0 (
echo Run this script as Administrator!
pause
exit
)

:: ================================
:: LOG FILE
:: ================================
set LOGFILE=%~dp0toolkit_log.txt

:MENU
cls
color 0A
title Windows Management Toolkit 2.0

echo.
echo  ==========================================================
echo                WINDOWS MANAGEMENT TOOLKIT 2.0
echo  ==========================================================
echo.
echo   [0]  Exit
echo   [1]  System Information
echo   [2]  System Repair (DISM + SFC)
echo   [3]  Check Disk (CHKDSK)
echo   [4]  Clean Temporary Files
echo   [5]  Network Reset
echo   [6]  Advanced Network Test
echo   [7]  Backup Drivers
echo   [8]  Startup Programs
echo   [9]  Service Manager
echo   [10] Kill Process
echo   [11] Windows Defender Scan
echo   [12] Full Optimization (AUTO)
echo   [13] WMIC activitad
echo.
echo  ----------------------------------------------------------
echo

set /p op=Select option:

if "%op%"=="0" exit
if "%op%"=="1" goto INFO
if "%op%"=="2" goto REPAIR
if "%op%"=="3" goto CHK
if "%op%"=="4" goto CLEAN
if "%op%"=="5" goto NETRESET
if "%op%"=="6" goto NETTEST
if "%op%"=="7" goto BACKUP
if "%op%"=="8" goto STARTUP
if "%op%"=="9" goto SERVICES
if "%op%"=="10" goto KILL
if "%op%"=="11" goto DEFENDER
if "%op%"=="12" goto FULL
if "%op%"=="13" goto WMIC

goto MENU

:: ================================
:INFO
cls
echo Opening system info...
echo [%date% %time%] INFO opened >> %LOGFILE%
msinfo32
pause
goto MENU

:: ================================
:REPAIR
cls
echo Running DISM...
DISM /Online /Cleanup-Image /RestoreHealth

echo Running SFC...
sfc /scannow

echo [%date% %time%] System repair executed >> %LOGFILE%
pause
goto MENU

:: ================================
:CHK
cls
echo Running CHKDSK...
echo This may require reboot.
chkdsk C: /f /r

echo [%date% %time%] CHKDSK executed >> %LOGFILE%
pause
goto MENU

:: ================================
:CLEAN
cls
echo Cleaning temp files...

del /s /q "%temp%*" >nul 2>&1
del /s /q "C:\Windows\Temp*" >nul 2>&1
powershell -command "Clear-RecycleBin -Force" >nul 2>&1

echo Done!
echo [%date% %time%] Temp cleaned >> %LOGFILE%
pause
goto MENU

:: ================================
:NETRESET
cls
echo Resetting network...

ipconfig /release
ipconfig /renew
ipconfig /flushdns
netsh winsock reset
netsh int ip reset

echo [%date% %time%] Network reset >> %LOGFILE%
pause
goto MENU

:: ================================
:NETTEST
cls
echo Testing network...

ping google.com
tracert google.com
nslookup google.com

echo [%date% %time%] Network test >> %LOGFILE%
pause
goto MENU

:: ================================
:BACKUP
cls
echo Backing up drivers...

mkdir C:\DriverBackup >nul 2>&1
dism /online /export-driver /destination:C:\DriverBackup

echo Backup saved in C:\DriverBackup
echo [%date% %time%] Driver backup >> %LOGFILE%
pause
goto MENU

:: ================================
:STARTUP
cls
echo Startup programs:

wmic startup get caption,command

echo.
set /p prog=Type program name to disable (or 0 to return):
if "%prog%"=="0" goto MENU

reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "%prog%" /f

echo [%date% %time%] Startup modified >> %LOGFILE%
pause
goto MENU

:: ================================
:SERVICES
cls
echo Services list:
sc query

echo.
set /p svc=Service name (or 0 to return):
if "%svc%"=="0" goto MENU

echo [1] Disable
echo [2] Enable
set /p act=Choose:

if "%act%"=="1" sc config %svc% start=disabled
if "%act%"=="2" sc config %svc% start=auto

echo [%date% %time%] Service %svc% modified >> %LOGFILE%
pause
goto MENU

:: ================================
:KILL
cls
tasklist

echo.
set /p proc=Process name:
taskkill /f /im %proc%

echo [%date% %time%] Process %proc% killed >> %LOGFILE%
pause
goto MENU

:: ================================
:DEFENDER
cls
echo Running Windows Defender scan...
powershell -Command "Start-MpScan -ScanType QuickScan"

echo [%date% %time%] Defender scan >> %LOGFILE%
pause
goto MENU

:: ================================
:FULL
cls
echo Running FULL OPTIMIZATION...

:: Clean
del /s /q "%temp%*" >nul 2>&1
del /s /q "C:\Windows\Temp*" >nul 2>&1

:: Network reset
ipconfig /flushdns >nul
netsh winsock reset >nul

:: Disable SysMain
sc config SysMain start=disabled >nul
net stop SysMain >nul 2>&1

:: Visual performance
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 2 /f >nul

echo Optimization complete!
echo [%date% %time%] Full optimization >> %LOGFILE%
pause
goto MENU

:WMIC
cls
echo Runing WMIC activitad 
dism /online /add-capability /capabilityname:WMIC~~~~
echo Done!
pause
goto MENU