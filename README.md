# Sawti

Telegram: https://t.me/sawtiai

Real-time AI voice conversion for live calls and audio recordings running locally on your computer

Built for clear natural speech and low latency — load your own RVC v2 `.pth` voice models and save up to 6 presets for instant switching

---

## Key Features

### Real-Time RVC v2 Voice Engine
- **Local & private processing** — all voice conversion runs on your own hardware with no cloud upload
- **RVC v2 with ContentVec** — preserves natural speech rhythm and tone while converting your voice
- **Up to 6 saved voice models** — load any `.pth` voice model and optional FAISS `.index` file with custom names · saved pitch / formant / volume / index mix · one-click switching from the Call Dock
- **Three pitch trackers** — switch between **SwiftF0** (fastest) · **FCPE** (balanced) · **RMVPE** (robust tracking)
- **Live pitch & formant controls** — adjust pitch shift (-24 to +24 st) and formant shift (-6 to +6) in real time
- **Optional 48 kHz AI upscaling** — built-in AP-BWE speech bandwidth extension for brighter high-frequency detail
- **Clickless SOLA crossfading** — smoothly blends audio blocks during long sentences without pops or clicks

### Call Dock & Live Controls
- **One-click live session** — start / mute / unmute / stop your voice right from the dock
- **Live output meter** — real-time call output level bar so you always know your signal is active
- **Background audio mixer** — load `WAV` / `MP3` / `FLAC` / `OGG` tracks with play/pause · loop · volume controls mixed *after* voice conversion so callers hear the clean original track
- **Instant laugh & sound clips** — add your own `WAV` / `MP3` / `FLAC` / `OGG` clips and trigger them during calls with automatic quiet lead-in trimming and smooth fade edges
- **Quick window tools** — pin **Keep dock on top** or minimize straight to the Windows system tray with quick Open / Mute / Quit actions

### Built-In Voice FX Studio (`Ctrl+Shift+E`)

Every Voice FX stage solves a specific real-time voice conversion problem and can be toggled or tuned live without restarting

#### Microphone
| Effect | Controls / Range | Why It Is Included |
| --- | --- | --- |
| **Mic cleaner** | 95 Hz HPF · Gate threshold (-72 to -30 dB) · Noise reduction (0–24 dB) | Cuts low desk rumble and quiet background hiss before conversion so room noise does not turn into AI artifacts |
| **Quiet speech** | Max boost (0–36 dB) | Smoothly lifts softer words and trailing sentence endings before conversion so quiet speech stays clear instead of dropping out |
| **Echo control** | Strength (0–100%) | Cancels your own converted voice when speaker playback bleeds back into your microphone during live calls |

#### Pitch
| Effect | Controls / Range | Why It Is Included |
| --- | --- | --- |
| **Consonants** | Protect (0.00–0.50 · lower = stronger) | Preserves voiceless consonants (`S` `T` `K` `P` `F`) and natural breath sounds so words stay crisp instead of getting blurred or swallowed by RVC |
| **Pitch guard** | Vocal-fry guard window (0–120 ms) · Causal median filter (1–7 frames) | Repairs sudden octave drops caused by vocal fry and removes pitch micro-jitter so your converted voice stays smooth and stable |

#### Tone
| Effect | Controls / Range | Why It Is Included |
| --- | --- | --- |
| **Equalizer** | Bass (180 Hz) · Low-mid (freq & Q) · Presence (freq & Q) · Treble (6 kHz) | Shapes vocal warmth · clarity · brightness to suit your microphone and target voice model with clickless transitions |
| **Sound equaliser** | Checkbox inside Equalizer | Automatically matches perceived loudness before and after EQ so boosting or cutting bands never causes sudden volume jumps |
| **Speech clarity** | Consonant detail (0–100%) | Emphasizes consonant detail before ContentVec feature extraction so spoken words come through sharper and easier to understand |
| **De-esser** | Max reduction (0–15 dB) · Sensitivity (5–9 kHz) | Dynamically softens harsh or piercing `S` and `SH` sibilance without dulling the rest of your voice |
| **Metallic tones** | Max suppression (0–12 dB) · Sensitivity (2.5–4.5 kHz) | Dynamically tames robotic or metallic upper-midrange resonance that neural vocoders can introduce on certain voices |
| **Vocal polish** | Air sheen (10–16 kHz) · Warmth (200–450 Hz) · Soft limiter | Adds studio body and crisp top-end air while gently soft-limiting loud peaks to prevent harsh digital clipping |

#### Mix
| Effect | Controls / Range | Why It Is Included |
| --- | --- | --- |
| **Compressor** | Threshold (-48 to 0 dB) · Ratio (1:1–10:1) | Evens out loud bursts and quieter phrases so your voice stays at a steady and comfortable call volume |
| **Dynamics blend** | Dynamics blend (0–100%) | Maps your original speaking volume envelope back onto the converted voice so whispers and emphasis feel natural rather than flat |
| **Reverb** | Mix (0–40%) · Room size (0–100%) | Adds subtle speech-ducking room ambience so the voice sits naturally in space without echoing over your words |

### Recording Conversion & CLI
- **Offline WAV export** — open **Settings → Files** to pick any `WAV` / `MP3` / `FLAC` / `OGG` recording and export a converted `WAV` with your active voice preset and Voice FX
- **Live file preview** — play a recording straight through your live voice preset to dial in settings hands-free
- **Command-line tools** — inspect audio devices · list presets · convert files · run latency benchmarks · launch live mode from a terminal

---

## Hardware Acceleration

| Backend | How Sawti Optimizes It |
| --- | --- |
| **NVIDIA CUDA** | Uses TorchScript freezing and **CUDA Graphs** to launch repeated audio blocks in a single GPU request for low latency |
| **AMD ROCm** | Supported on compatible Windows 11 AMD GPUs via `setup.bat amd` |
| **CPU Mode** | Runs an automatic speed test before going live to calibrate buffer reserve · pins physical CPU cores · scales threads dynamically · keeps SwiftF0 on one thread |

Sawti saves your **block length** and **extra context** separately for GPU and CPU modes so switching hardware never overwrites your tuning

---

## Getting Started on Windows

Windows 10 and 11 (64-bit) include an embedded Python 3.12 runtime so no manual Python install is needed

You only need an internet connection and a few GB of free disk space for the Python dependencies

1. Extract the complete `Sawti.zip` archive
2. Double-click `setup.bat` and accept the license (`Y`)
3. Choose your hardware when prompted:
   - `N` — NVIDIA GPU (CUDA)
   - `A` — AMD ROCm (compatible Windows 11 GPUs)
   - `C` — CPU only
4. Launch Sawti with `start.bat`

If the first download pauses or drops simply run `setup.bat` again

To switch hardware later close Sawti and run one of these from a terminal in the Sawti folder:

```bat
setup.bat nvidia
setup.bat amd
setup.bat cpu
```

---

## Using Sawti on a Call

### Virtual Audio Cable
- Already use a virtual audio cable? Keep using it
- On Windows **VB-CABLE Pack 46** is included unmodified in `sawti\vbcable`
- Sawti never installs drivers automatically — if you need VB-CABLE right-click `VBCABLE_Setup_x64.exe` → **Run as administrator** → **Install Driver** → restart Windows
- VB-CABLE is donationware by VB-Audio — all contributions are welcome at https://www.vb-cable.com

### Audio Routing
1. Click **Add model** on the Call Dock (or open **Settings → Model**) to load your `.pth` voice model — save up to 6 models with their own name · `.index` · pitch · formant · volume
2. Open **Settings → Audio** and select your microphone (click **Find devices** if it does not appear)
3. Under **Voice output** pick `CABLE Input` (or your own virtual cable playback device)
4. In your call app set the microphone input to `CABLE Output` (or your virtual cable recording device)
5. Click **Start voice** on the Call Dock — use the same button to mute or unmute during your call

### Quick Test Without a Call
Add or pick a `.pth` voice model on the Call Dock → open **Settings → Files** → click **Pick audio** on a short voice clip → click **Export WAV** to hear the converted result

### Tuning Tips
- Open **Settings → Tuning** to adjust **Block length** · **Extra context** · **Crossfade** · **SOLA search** · **Silence threshold**
- Lower **Block length** for faster response or raise it slightly if audio cuts out on busy systems
- Only load `.pth` voice models from sources you trust

---

## Linux and macOS (Experimental)

Supports **Linux x86-64 (glibc)** and **macOS 14+ (Apple Silicon & Intel Universal)**

Install **Python 3.12 with Tk support** first (plus **PortAudio** on Linux) then open a terminal in the Sawti folder:

```sh
# CPU setup (Linux or macOS)
sh setup.sh

# NVIDIA CUDA setup (Linux x86-64)
sh setup.sh nvidia

# Launch Sawti
sh start.sh
```

Set `PYTHON=/path/to/python3.12` before running `setup.sh` if multiple Python versions are installed

---

## Note About Android USB Streaming

USB streaming to Android is still under development and testing in the private version of Sawti

Phone controls may appear in this build but Android streaming is not supported in the public release yet

---

## Updating Sawti

Back up these two folders before replacing your installation to keep all settings and custom voices:

- `sawti/configs`
- `sawti/assets/models/presets`

---

## License

Sawti is proprietary freeware covered by [LICENSE.txt](LICENSE.txt)

- Free to download / install / use on devices you own or control
- Written permission is required to modify / redistribute / resell / reverse engineer the software
- To share Sawti with a friend please send the official download link

---

## Acknowledgments & Third-Party Notices

Special thanks to the **AP-BWE** developers (Copyright (c) 2023 Ye-Xin Lu — https://github.com/yxlu-0102/AP-BWE) for the MIT-licensed 48 kHz speech bandwidth extension model

VB-CABLE is donationware by Vincent Burel / VB-Audio (https://www.vb-cable.com)

All bundled third-party software and pretrained models remain under their own licenses — see [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt) for complete credits and license texts
