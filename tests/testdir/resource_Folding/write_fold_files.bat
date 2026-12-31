@echo off

rem Drop one or more .src/.sub files on this file.
rem Writes the folds of <file> to <file>.folds, an existing list is overwritten.
rem Check the folding by hand first!

setlocal
if "%~1"=="" echo Drop one or more .src/.sub files on this file.
set VIMRUNTIME=
set "HERE=%~dp0..\..\"

:NEXT
if "%~1"=="" goto DONE
call :WRITE "%~f1"
shift /1
goto NEXT

:DONE
pause
exit /b

:WRITE
set "FOLD_FILE=%~1"
pushd "%HERE%"
vim --clean --not-a-term -n -S testdir/resource_Folding/write_fold_files.vim
if errorlevel 1 (type errors.txt) else (echo Written: "%~1.folds")
popd
exit /b
