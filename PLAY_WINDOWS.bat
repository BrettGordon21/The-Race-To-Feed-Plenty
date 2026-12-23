@echo off
setlocal
cd /d "%~dp0"
set "ROOT=%CD%"
if not defined GODOT_BIN (
  if exist "%ROOT%\Godot.exe" set "GODOT_BIN=%ROOT%\Godot.exe"
)
if not defined GODOT_BIN (
  where godot.exe >nul 2>&1 && set "GODOT_BIN=godot.exe"
)
if not defined GODOT_BIN (
  echo Download the standard Godot 4 editor from https://godotengine.org/download/
  echo Extract the Godot executable, rename or copy it as Godot.exe next to this launcher,
  echo or set the GODOT_BIN environment variable to its full path.
  echo Alternatively import game\project.godot using Godot Project Manager.
  pause
  exit /b 1
)
if exist "%ROOT%\rust-core\target\release\race-feed-core.exe" set "RACE_FEED_RUST=%ROOT%\rust-core\target\release\race-feed-core.exe"
"%GODOT_BIN%" --headless --path "%ROOT%\game" --editor --import --quit
if errorlevel 1 (
  pause
  exit /b 1
)
"%GODOT_BIN%" --path "%ROOT%\game"
