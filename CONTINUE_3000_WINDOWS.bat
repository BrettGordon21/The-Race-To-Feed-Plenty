@echo off
cd /d "%~dp0"
if not defined GODOT_BIN set GODOT_BIN=Godot.exe
set AUTOPLAY_START=res://data/actual_v090_checkpoint.json
set AUTOPLAY_OUTPUT=%CD%\docs\endurance_v010\LOCAL_ACTUAL_3000
if exist "%AUTOPLAY_OUTPUT%.checkpoint.save.json" set AUTOPLAY_START=%AUTOPLAY_OUTPUT%.checkpoint.save.json
if exist "%AUTOPLAY_OUTPUT%.previous.save.json" set AUTOPLAY_START=%AUTOPLAY_OUTPUT%.checkpoint.save.json
set AUTOPLAY_TARGET_DAY=1180580
set AUTOPLAY_ELECTIONS=1
set AUTOPLAY_CHECKPOINT_YEARS=5
echo Running the actual daily simulation to day 1180580.
"%GODOT_BIN%" --headless --path game --editor --import --quit
if errorlevel 1 exit /b %errorlevel%
"%GODOT_BIN%" --headless --path game --script res://tests/long_test.gd
if errorlevel 1 exit /b %errorlevel%
echo Verify: python scripts\audit_v010.py --require-complete
pause
