@echo off
cd /d "%~dp0.."
if not defined GODOT_BIN set GODOT_BIN=Godot.exe
"%GODOT_BIN%" --headless --path game --editor --import --quit
if errorlevel 1 exit /b %errorlevel%
if not exist docs mkdir docs
set AUTOPLAY_DAYS=80300
set AUTOPLAY_OUTPUT=%CD%\docs\LOCAL_VICTORY_TEST.json
"%GODOT_BIN%" --headless --path game --script res://tests/victory_test.gd
exit /b %errorlevel%
