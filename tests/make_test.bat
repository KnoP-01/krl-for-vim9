@echo off
setlocal
cd /d "%~dp0"
set VIMRUNTIME=
if not "%~1"=="" set "TEST_FILTER=%~1"
vim --clean --not-a-term -S runtest.vim -c "qa!"
if errorlevel 1 (type errors.txt) else (echo All tests passed)
pause
