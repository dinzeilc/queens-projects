@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-PlusMinus.ps1"
if errorlevel 1 (
  echo Installation failed. Please check that the project files are all in this folder.
  pause
  exit /b 1
)
echo.
echo Installed. You can now open Plus Minus from the desktop or Start menu.
pause
