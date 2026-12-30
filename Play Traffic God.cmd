@echo off
cd /d "%~dp0"
if exist ".tools\Godot_v4.4.1-stable_win64.exe" (
  start "" ".tools\Godot_v4.4.1-stable_win64.exe" --path .
) else (
  godot --path .
  if errorlevel 1 pause
)
