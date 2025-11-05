# TEN VAD on Raspberry Pi

TEN VAD supports Raspberry Pi through native compilation with ONNX Runtime. This guide will help you get started with voice activity detection on your Raspberry Pi device.

## Important Note About Binary Compatibility

⚠️ **The prebuilt ARM libraries from the Android builds have page alignment issues on standard Linux ARM systems.** The error "ELF load command address/offset not page-aligned" occurs because Android uses 4KB page alignment while Raspberry Pi OS and other Linux ARM systems typically use 64KB pages.

**Solution:** Build TEN VAD from source using ONNX Runtime (instructions below). This provides native ARM64 Linux compatibility.

## Supported Models

- **Raspberry Pi 5, 4, 3** (64-bit): ARMv8/ARM64 architecture ✅ **Recommended**
- **Raspberry Pi 3, 2** (32-bit): ARMv7 architecture ⚠️ Limited support (requires 64-bit OS for ONNX Runtime)

**Recommendation:** Use 64-bit Raspberry Pi OS for best compatibility and performance.

## Installation Methods

### Method 1: Build from Source with ONNX Runtime (Recommended)

This is the **only reliable method** for Raspberry Pi due to binary compatibility requirements.

#### System Requirements
- Raspberry Pi 3/4/5 running **64-bit** Raspberry Pi OS
- CMake (3.10 or higher)
- GCC/Clang compiler
- wget (for automatic ONNX Runtime download)
- Internet connection (for first build)

#### Install Build Dependencies

```bash
sudo apt update
sudo apt install cmake build-essential wget
```

#### Build and Run

1. Clone the repository:
```bash
git clone https://github.com/TEN-framework/ten-vad.git
cd ten-vad
```

2. Build with automatic ONNX Runtime download:
```bash
cd examples_onnx
./build-and-deploy-raspberry-pi.sh
```

The script will:
- Auto-detect your ARM64 architecture
- Download ONNX Runtime (ARM64) automatically (~50MB)
- Build TEN VAD library from source
- Run a demo with test audio
- Create `libten_vad.so` in `build-linux/aarch64/`

#### Manual ONNX Runtime Installation (Alternative)

If you prefer to download ONNX Runtime manually:

1. Download ONNX Runtime for Linux ARM64:
```bash
wget https://github.com/microsoft/onnxruntime/releases/download/v1.17.1/onnxruntime-linux-aarch64-1.17.1.tgz
tar -xzf onnxruntime-linux-aarch64-1.17.1.tgz
```

2. Build with custom path:
```bash
cd examples_onnx
./build-and-deploy-raspberry-pi.sh --ort-path /path/to/onnxruntime-linux-aarch64-1.17.1
```

### Method 2: Python Usage (After Building)

Once you've built the library using Method 1, you can use it from Python:

1. Copy the built library to the lib directory:
```bash
# From the examples_onnx directory
mkdir -p ../lib/Linux/arm64
cp build-linux/aarch64/libten_vad.so ../lib/Linux/arm64/
```

2. Install Python dependencies:
```bash
pip install numpy scipy
```

3. Use in Python:
```python
from ten_vad import TenVad

# Initialize VAD
vad = TenVad(hop_size=256, threshold=0.5)

# Process audio chunks
# audio_chunk should be int16 numpy array of shape [hop_size]
probability, is_speech = vad.process(audio_chunk)
```

4. Or run the Python demo:
```bash
cd examples
python test.py s0724-s0730.wav out.txt
```

## Performance on Raspberry Pi

TEN VAD is optimized for real-time performance on embedded systems:

### Expected Performance
- **Raspberry Pi 5**: RTF ≈ 0.015-0.025 (excellent)
- **Raspberry Pi 4**: RTF ≈ 0.025-0.035 (excellent)
- **Raspberry Pi 3**: RTF ≈ 0.040-0.060 (good)

*RTF (Real-Time Factor) < 1.0 means real-time processing is possible*

### Library Size
- Native ARM64 build: ~320-400KB
- ONNX Runtime: ~50MB (one-time download)

## Architecture Details

TEN VAD on Raspberry Pi uses:
- **Source compilation** with ONNX Runtime for native ARM64 Linux compatibility
- **ONNX model**: `src/onnx_model/ten-vad.onnx` (315KB)
- **Minimal dependencies**: Standard C libraries + ONNX Runtime

## Troubleshooting

### "ELF load command address/offset not page-aligned"

**Cause:** Trying to use prebuilt Android ARM libraries on Linux ARM.

**Solution:** Build from source using the ONNX Runtime method (see Method 1 above).

### CMake Not Found

```bash
sudo apt update
sudo apt install cmake
```

### Build Fails with Compiler Errors

Ensure you have build essentials:
```bash
sudo apt install build-essential
```

### ONNX Runtime Download Fails

Download manually from: https://github.com/microsoft/onnxruntime/releases

Look for: `onnxruntime-linux-aarch64-1.17.1.tgz` (or newer version)

Then build with:
```bash
./build-and-deploy-raspberry-pi.sh --ort-path /path/to/onnxruntime
```

### Python Cannot Find Library

Verify your architecture is detected:
```bash
python3 -c "import platform; print(f'System: {platform.system()}, Machine: {platform.machine()}')"
```

Expected: `System: Linux, Machine: aarch64`

If the library still can't be found, make sure you copied it to the correct location:
```bash
ls -la lib/Linux/arm64/libten_vad.so
```

### 32-bit Raspberry Pi OS

ONNX Runtime requires 64-bit OS. Options:
1. **Recommended:** Install 64-bit Raspberry Pi OS
2. **Alternative:** Use lightweight models without ONNX (not officially supported)

## Example Applications

### Real-time Audio Processing

TEN VAD is ideal for Raspberry Pi projects:
- Voice-controlled IoT devices
- Smart home voice assistants
- Edge AI voice interfaces
- Embedded speech recognition systems
- Audio surveillance and monitoring

### Integration with Audio Hardware

Compatible with common Raspberry Pi audio interfaces:
- USB microphones
- USB audio adapters
- Raspberry Pi HAT audio boards (e.g., ReSpeaker)
- I2S audio interfaces

### Sample Code

```python
import numpy as np
from scipy.io import wavfile
from ten_vad import TenVad

# Read audio file
sample_rate, audio = wavfile.read('audio.wav')

# Resample to 16kHz if needed
# TEN VAD requires 16kHz input

# Initialize VAD
vad = TenVad(hop_size=256, threshold=0.5)

# Process audio in chunks
hop_size = 256
results = []

for i in range(0, len(audio) - hop_size, hop_size):
    chunk = audio[i:i + hop_size].astype(np.int16)
    probability, is_speech = vad.process(chunk)
    results.append({'frame': i, 'speech': is_speech, 'prob': probability})

print(f"Processed {len(results)} frames")
```

## Additional Resources

- [Main Documentation](README.md)
- [ONNX Build Examples](examples_onnx/)
- [Source Code](src/)
- [GitHub Issues](https://github.com/TEN-framework/ten-vad/issues)

## Community

Join the TEN Framework community:
- [Discord](https://discord.gg/VnPftUzAMJ)
- [GitHub Discussions](https://github.com/TEN-framework/ten-vad/discussions/)

## Technical Details

### Why ONNX Runtime?

ONNX Runtime provides:
- Native ARM64 Linux compatibility
- Cross-platform consistency
- Optimized inference performance
- Official ARM64 builds from Microsoft

### Build Process

The build script:
1. Detects ARM64 architecture
2. Downloads ONNX Runtime for Linux ARM64
3. Compiles TEN VAD source code
4. Links with ONNX Runtime
5. Creates native `libten_vad.so`

### Files Created

```
examples_onnx/
├── build-linux/aarch64/
│   ├── libten_vad.so       # Native ARM64 library
│   ├── ten_vad_demo        # Demo executable
│   └── out.txt             # VAD results
└── onnxruntime-linux-aarch64-1.17.1/  # ONNX Runtime (cached)
```

## License

This project is licensed under Apache 2.0 with certain conditions. See the [LICENSE](LICENSE) file for details.
