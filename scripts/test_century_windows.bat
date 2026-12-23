@echo off
cd /d "%~dp0.."
if not defined GODOT_BIN set "GODOT_BIN=godot.exe"
"%GODOT_BIN%" --headless --path game --editor --import --quit
if errorlevel 1 exit /b 1
set AUTOPLAY_DAYS=36500
set "AUTOPLAY_OUTPUT=%CD%\docs\AUTOPLAY_100_YEAR_LOCAL_REPORT.json"
"%GODOT_BIN%" --headless --path game --script res://tests/autoplay_test.gd
