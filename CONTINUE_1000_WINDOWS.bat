@echo off
cd /d "%~dp0"
if not defined GODOT_BIN set GODOT_BIN=Godot.exe
set AUTOPLAY_START=res://data/actual_1000_checkpoint.json
set AUTOPLAY_OUTPUT=%CD%\docs\LOCAL_ACTUAL_1000
if exist "%AUTOPLAY_OUTPUT%.checkpoint.save.json" set AUTOPLAY_START=%AUTOPLAY_OUTPUT%.checkpoint.save.json
if exist "%AUTOPLAY_OUTPUT%.previous.save.json" set AUTOPLAY_START=%AUTOPLAY_OUTPUT%.checkpoint.save.json
set AUTOPLAY_TARGET_DAY=450580
echo Running actual daily simulation to day 450580.
"%GODOT_BIN%" --headless --path game --editor --import --quit
if errorlevel 1 exit /b %errorlevel%
"%GODOT_BIN%" --headless --path game --script res://tests/long_test.gd
pause
