@echo off
setlocal
set "APPDATA=%LOCALAPPDATA%\WangGui_First_Bites_Sample"
set "slot=%APPDATA%\WangGui_ADV_Short_v3"
if not exist "%slot%\." mkdir "%slot%"
if not exist "%slot%\." exit /b 1
if not exist "%slot%\short_v3.cfg" if not exist "%slot%\short_v3.cfg.bak" (
  copy /b "%~dp0samples\first_bites.cfg" "%slot%\short_v3.cfg" >nul
  if errorlevel 1 exit /b 1
)
start "" "%~dp0WangGui_ADV.exe" %*
