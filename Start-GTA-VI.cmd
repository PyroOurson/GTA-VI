@echo off
rem SPDX-License-Identifier: MIT
rem Copyright (c) 2026 PyroOurson
setlocal EnableExtensions DisableDelayedExpansion
title GTA VI Setup - Tequila
set "GTA_VI_POWERSHELL=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "GTA_VI_POWERSHELL=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%GTA_VI_POWERSHELL%" (
    echo Windows PowerShell could not be found. This package requires Windows 10 or later.
    pause
    exit /b 1
)
"%GTA_VI_POWERSHELL%" -NoLogo -NoProfile -File "%~dp0GTA-VI.ps1" -Action Start
set "GTA_VI_EXIT_CODE=%ERRORLEVEL%"
echo.
if not "%GTA_VI_EXIT_CODE%"=="0" (
    echo Setup stopped. Read the first error above.
    echo Help: "%~dp0docs\TROUBLESHOOTING.md"
    echo If Windows says scripts are disabled, see the PowerShell policy section in that guide.
)
pause
exit /b %GTA_VI_EXIT_CODE%
