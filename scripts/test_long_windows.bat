@echo off
cd /d "%~dp0.."
if not defined GODOT_BIN set GODOT_BIN=Godot.exe
set YEARS=%~1
if "%YEARS%"=="" set YEARS=500
set AUTOPLAY_START=%~2
if "%AUTOPLAY_START%"=="" set AUTOPLAY_START=res://data/victory_world.json
if "%AUTOPLAY_START%"=="fresh" set AUTOPLAY_START=
set /a AUTOPLAY_DAYS=YEARS*365
set AUTOPLAY_OUTPUT=%CD%\docs\LOCAL_LONG_%YEARS%
"%GODOT_BIN%" --headless --path game --editor --import --quit
if errorlevel 1 exit /b %errorlevel%
"%GODOT_BIN%" --headless --path game --script res://tests/long_test.gd
exit /b %errorlevel%
