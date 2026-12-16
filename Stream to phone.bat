@echo off
setlocal DisableDelayedExpansion
cd /d "%~dp0" || exit /b 1
call ".\setup.bat" --check-license
if errorlevel 1 (
    pause
    exit /b 1
)
if not exist "runtime\Lib\site-packages\torch\version.py" (
    echo Run setup.bat from this folder before starting Sawti.
    pause
    exit /b 1
)
"runtime\python.exe" -u -c "from sawti.cable_stream import run; run()"
if errorlevel 1 pause
