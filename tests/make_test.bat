@echo off

rem Par 1: Filter as regex in "", e.g. "fold\|keyword"
rem Par 2: Plugin path in "" relative to the folder where make_test.bat (this file) resides

if    "%~1"=="/?"     goto HELP
if    "%~1"=="-?"     goto HELP
if /i "%~1"=="/h"     goto HELP
if /i "%~1"=="-h"     goto HELP
if /i "%~1"=="/help"  goto HELP
if /i "%~1"=="--help" goto HELP

setlocal
cd /d "%~dp0"
set VIMRUNTIME=
if not "%~1"=="" set "TEST_FILTER=%~1"
if not "%~2"=="" set "KRL_PLUGIN=%~2"
vim --clean --not-a-term -S runtest.vim -c "qa!"
if errorlevel 1 (type errors.txt) else (echo All tests passed)
pause
exit /b

:HELP
echo.
echo make_test.bat [Par 1] [Par 2]
echo.
echo Par 1: Filter as regex in "", e.g. "fold\|keyword".
echo        Use "." as filter if you want to pass only par 2.
echo Par 2: Plugin path in "" relative to the folder where
echo        make_test.bat (this file) resides.
