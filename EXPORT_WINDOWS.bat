@echo off
cd /d "%~dp0"
if not defined GODOT_BIN set GODOT_BIN=Godot.exe
"%GODOT_BIN%" --headless --path game --editor --import --quit
if errorlevel 1 exit /b %errorlevel%
if not exist dist mkdir dist
"%GODOT_BIN%" --headless --path game --export-release "Windows Desktop" "%CD%\dist\The Race to Feed the World.exe"
if errorlevel 1 exit /b %errorlevel%
echo Export complete. Keep any PCK file alongside the executable.
pause
