@echo off
setlocal
cd /d "%~dp0..\rust-core"
cargo test
if errorlevel 1 exit /b 1
cargo build --release
if errorlevel 1 exit /b 1
echo Native binary built. PLAY_WINDOWS.bat will discover it.
pause
