@echo off
setlocal DisableDelayedExpansion
cd /d "%~dp0" || exit /b 1
if not defined LOCALAPPDATA goto license_error
if not exist "LICENSE.txt" goto license_error
for %%F in ("LICENSE.txt") do if %%~zF EQU 0 goto license_error
set "receipt=%LOCALAPPDATA%\Sawti\accepted-license.txt"
if exist "%receipt%" (
    fc.exe /b "LICENSE.txt" "%receipt%" >nul 2>&1
    if not errorlevel 1 goto accepted
)
if /i "%~1"=="--check-license" (
    echo Run setup.bat and accept the Sawti license before starting Sawti.
    exit /b 1
)
type "LICENSE.txt" || goto license_error
echo.
choice /C YN /N /M "Do you agree to the Sawti license? [Y] Yes  [N] No "
if errorlevel 2 goto declined
if not errorlevel 1 goto declined
if not exist "%LOCALAPPDATA%\Sawti\" (
    mkdir "%LOCALAPPDATA%\Sawti" || goto license_error
)
copy /Y "LICENSE.txt" "%receipt%" >nul || goto license_error
fc.exe /b "LICENSE.txt" "%receipt%" >nul 2>&1 || goto license_error

:accepted
if /i "%~1"=="--check-license" exit /b 0
set "PIP_DISABLE_PIP_VERSION_CHECK=1"
set "PIP_DEFAULT_TIMEOUT=90"
set "PY=runtime\python.exe"
set "compute=%~1"
if not exist "%PY%" goto incomplete
if not exist "runtime\python312.zip" goto incomplete
if not exist "sawti\setup_tools.cp312-win_amd64.pyd" goto incomplete
if not exist "sawti\assets\tkinter3128.zip" goto incomplete
if not exist "runtime\Lib\site-packages" mkdir "runtime\Lib\site-packages"
if not exist "runtime\Scripts" mkdir "runtime\Scripts"
if not exist "sawti\configs" mkdir "sawti\configs"
if defined compute goto profile
if exist "runtime\Lib\site-packages\torch\version.py" (
    set "compute=auto"
    goto profile
)
choice /C NAC /N /M "Choose [N] NVIDIA, [A] AMD ROCm on supported Windows 11 GPUs, [C] CPU only "
if errorlevel 255 goto failed
if errorlevel 3 (set "compute=cpu") else if errorlevel 2 (set "compute=amd") else if errorlevel 1 (set "compute=nvidia") else goto failed

:profile
for %%G in (cpu amd nvidia auto) do if /I "%compute%"=="%%G" goto install
echo Use setup.bat cpu, setup.bat nvidia or setup.bat amd.
exit /b 1

:install
echo [1/5] Preparing Sawti's Python runtime
"%PY%" -c "import tkinter; tkinter.Tcl()" 2>nul
if errorlevel 1 (
    "%PY%" -m zipfile -e "sawti\assets\tkinter3128.zip" runtime
    if errorlevel 1 goto failed
    "%PY%" -c "import tkinter; tkinter.Tcl()"
    if errorlevel 1 goto failed
)
"%PY%" -m pip --version >nul 2>&1
if errorlevel 1 (
    curl.exe -fsSL --retry 3 "https://bootstrap.pypa.io/get-pip.py" -o "runtime\get-pip.py"
    if errorlevel 1 goto failed
    "%PY%" "runtime\get-pip.py" --no-setuptools --no-wheel --no-warn-script-location
    if errorlevel 1 goto failed
    del "runtime\get-pip.py"
)
"%PY%" -m pip install --no-warn-script-location setuptools wheel numpy==1.26.4
if errorlevel 1 goto failed

echo [2/5] Installing the %compute% compute packages
"%PY%" -c "import sys; sys.path.insert(0, 'sawti'); from setup_tools import main; main()" --compute "%compute%"
if errorlevel 1 goto failed

echo [3/5] Installing audio and interface packages
"%PY%" -m pip install --no-warn-script-location numpy==1.26.4 scipy sounddevice==0.5.1 soundfile==0.13.1 soxr==1.0.0 ^
    local-attention==1.9.15 faiss-cpu==1.12.0 customtkinter==5.2.2 librosa==0.9.1 pywin32==308 ^
    numba==0.61.2 keyboard==0.13.5 pystray==0.19.5 pillow psutil onnxruntime==1.32.0 swift-f0==0.3.0
if errorlevel 1 goto failed

echo [4/5] Installing pitch tracking packages
"%PY%" -m pip install --no-warn-script-location --no-build-isolation numpy==1.26.4 torchfcpe==0.0.4 https://github.com/xavriley/RMVPE/archive/37a4b6254c4fa6eb73898177aa4e70749eb665f3.zip
if errorlevel 1 goto failed
"%PY%" -c "import sys; sys.path.insert(0, 'sawti'); from setup_tools import main; main()" --librosa --assets
if errorlevel 1 goto failed

echo [5/5] Checking the installation
"%PY%" -m pip check
if errorlevel 1 goto failed
"%PY%" -c "from sawti import SawtiApp; from rmvpe import RMVPE; from torchfcpe.models_infer import spawn_infer_model_from_pt; import swift_f0.core"
if errorlevel 1 goto failed
echo Sawti is ready. Open start.bat to launch.
if "%~1"=="" pause
exit /b 0

:incomplete
echo Extract the complete Sawti ZIP before running setup.
:failed
echo Setup did not finish. Check the message above and run setup.bat again.
if "%~1"=="" pause
exit /b 1

:declined
echo License not accepted. Setup stopped.
exit /b 1

:license_error
echo Unable to read the license or save your acceptance. Check LICENSE.txt and your folder permissions.
exit /b 1
