#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ ! -s "LICENSE.txt" ] || [ -z "${HOME:-}" ]; then
    echo "Unable to read LICENSE.txt or determine your home directory." >&2
    exit 1
fi
if [ "$(uname -s)" = Darwin ]; then
    receipt_dir="$HOME/Library/Application Support/Sawti"
else
    receipt_dir="${XDG_DATA_HOME:-$HOME/.local/share}/sawti"
fi
receipt="$receipt_dir/accepted-license.txt"
if ! { [ -f "$receipt" ] && cmp -s "LICENSE.txt" "$receipt"; }; then
    if [ "${1:-}" = "--check-license" ]; then
        echo "Run sh setup.sh and accept the Sawti license before starting Sawti." >&2
        exit 1
    fi
    cat "LICENSE.txt"
    printf '\nDo you agree to the Sawti license? [Y] Yes  [N] No: '
    IFS= read -r answer || answer=""
    case "$answer" in
        [Yy]|[Yy][Ee][Ss]) ;;
        *) echo "License not accepted. Setup stopped." >&2; exit 1 ;;
    esac
    mkdir -p "$receipt_dir"
    cp "LICENSE.txt" "$receipt"
    cmp -s "LICENSE.txt" "$receipt"
fi
if [ "${1:-}" = "--check-license" ]; then
    exit 0
fi
platform="$(uname -s)-$(uname -m)"
profile=${1:-cpu}
case "$platform:$profile" in
    Darwin-arm64:cpu) torch=2.8.0 ;;
    Darwin-x86_64:cpu) torch=2.2.2 ;;
    Linux-x86_64:cpu) torch=2.8.0 ;;
    Linux-x86_64:nvidia) torch=2.8.0 ;;
    *) echo "Use CPU on macOS or CPU/NVIDIA on Linux x86-64." >&2; exit 1 ;;
esac
mkdir -p sawti/configs
venv="runtime/$platform"
"${PYTHON:-python3.12}" -m venv "$venv"
py="$venv/bin/python"
"$py" -c 'import sys, tkinter; assert sys.version_info[:2] == (3, 12) and sys.implementation.name == "cpython", "Sawti needs CPython 3.12"'
if [ "$(uname -s)" = Linux ]; then
    "$py" -c 'from ctypes.util import find_library; assert find_library("portaudio"), "Install PortAudio before running setup"'
fi
"$py" -m pip install --upgrade pip setuptools wheel
set -- "torch==$torch" "torchaudio==$torch"
if [ "$(uname -s)" = Linux ]; then
    index=cpu
    if [ "$profile" = nvidia ]; then index=cu128; fi
    set -- "$@" --index-url "https://download.pytorch.org/whl/$index"
fi
"$py" -m pip install "$@"
"$py" -m pip install numpy==1.26.4 scipy sounddevice==0.5.1 soundfile==0.13.1 soxr==1.0.0 \
    local-attention==1.9.15 faiss-cpu==1.12.0 customtkinter==5.2.2 librosa==0.9.1 \
    numba==0.61.2 pillow psutil onnxruntime==1.20.1 swift-f0==0.3.0 transformers==4.47.1
"$py" -m pip install --no-build-isolation numpy==1.26.4 torchfcpe==0.0.4 \
    https://github.com/xavriley/RMVPE/archive/37a4b6254c4fa6eb73898177aa4e70749eb665f3.zip
"$py" -c "import sys; sys.path.insert(0, 'sawti'); from setup_tools import main; main()" --librosa --assets
"$py" -m pip check
"$py" -c "from sawti import SawtiApp; from rmvpe import RMVPE; from torchfcpe.models_infer import spawn_infer_model_from_pt; import swift_f0.core"
echo 'Sawti is ready. Run sh start.sh'
