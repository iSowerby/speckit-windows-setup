@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not exist "%~dp0speckit-windows-setup.ps1" (
    echo Put speckit-windows-setup.ps1 next to this batch file and try again.
    echo Press any key to exit...
    pause >nul
    exit /b 1
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0speckit-windows-setup.ps1"
set "setupExit=%errorlevel%"
echo Press any key to exit...
pause >nul
exit /b %setupExit%
