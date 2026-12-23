@echo off
cd /d "%~dp0"
if not defined GODOT_BIN set GODOT_BIN=Godot.exe
set AUTOPLAY_START=res://data/actual_v010_checkpoint.json
set AUTOPLAY_OUTPUT=%CD%\docs\endurance_v011\LOCAL_ACTUAL_4000
if exist "%AUTOPLAY_OUTPUT%.checkpoint.save.json" set AUTOPLAY_START=%AUTOPLAY_OUTPUT%.checkpoint.save.json
if exist "%AUTOPLAY_OUTPUT%.previous.save.json" set AUTOPLAY_START=%AUTOPLAY_OUTPUT%.checkpoint.save.json
set AUTOPLAY_TARGET_DAY=1545580
set AUTOPLAY_ELECTIONS=1
set AUTOPLAY_CHECKPOINT_YEARS=5
echo Running the actual daily simulation to day 1545580.
"%GODOT_BIN%" --headless --path game --editor --import --quit
if errorlevel 1 exit /b %errorlevel%
"%GODOT_BIN%" --headless --path game --script res://tests/long_test.gd
if errorlevel 1 exit /b %errorlevel%
echo Verify: python scripts\audit_v011.py --require-complete
pause
