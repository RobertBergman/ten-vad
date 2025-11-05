# TEN VAD on Raspberry Pi

TEN VAD now supports Raspberry Pi! This guide will help you get started with voice activity detection on your Raspberry Pi device.

## Supported Models

- **Raspberry Pi 5, 4, 3** (64-bit): ARMv8/ARM64 architecture
- **Raspberry Pi 3, 2** (32-bit): ARMv7 architecture

## Requirements

### System Requirements
- Raspberry Pi OS (formerly Raspbian) or compatible Linux distribution
- Python 3.8 or higher
- Standard C libraries (should be pre-installed)

### Python Dependencies
```bash
pip install numpy scipy
```

For running the demo examples and plotting performance curves:
```bash
pip install -r examples/requirements.txt
```

## Quick Start

### Option 1: Python Usage (Recommended)

1. Clone the repository:
```bash
git clone https://github.com/TEN-framework/ten-vad.git
cd ten-vad
```

2. Install Python dependencies:
```bash
pip install numpy scipy
```

3. Run the Python demo:
```bash
cd examples
python test.py s0724-s0730.wav out.txt
```

The Python interface automatically detects your Raspberry Pi's ARM architecture and loads the appropriate library.

### Option 2: C Usage

1. Install build dependencies:
```bash
sudo apt update
sudo apt install cmake clang
```

2. Navigate to examples and run the build script:
```bash
cd examples
./build-and-deploy-raspberry-pi.sh
```

The script automatically detects your ARM architecture (32-bit or 64-bit) and builds accordingly.

## Performance

TEN VAD is optimized for real-time performance even on Raspberry Pi hardware. The lightweight design ensures:

- Low CPU usage suitable for embedded systems
- Real-time processing capabilities
- Minimal memory footprint (306-532KB depending on architecture)

### Expected RTF (Real-Time Factor)
Based on similar ARM devices tested:
- Raspberry Pi 4/5: RTF ≈ 0.02-0.03 (excellent real-time performance)
- Raspberry Pi 3: RTF ≈ 0.04-0.06 (good real-time performance)
- Raspberry Pi 2: RTF ≈ 0.06-0.08 (acceptable real-time performance)

*RTF < 1.0 means real-time processing is possible*

## Architecture Details

TEN VAD uses the ARM-optimized libraries:
- **64-bit ARM** (aarch64): Uses `lib/Linux/arm64/libten_vad.so`
- **32-bit ARM** (armv7l): Uses `lib/Linux/armv7/libten_vad.so`

These libraries are based on the Android ARM builds and have minimal dependencies (only standard C libraries: libm, libdl, libc).

## Troubleshooting

### Library Loading Issues

If you encounter library loading errors:

1. Check your architecture:
```bash
uname -m
```

2. Verify the library exists:
```bash
# For 64-bit ARM
ls -la lib/Linux/arm64/libten_vad.so

# For 32-bit ARM
ls -la lib/Linux/armv7/libten_vad.so
```

3. Ensure standard libraries are installed:
```bash
sudo apt update
sudo apt install libc6
```

### Python Import Errors

If Python cannot find the library:

```bash
# Verify Python can detect your ARM architecture
python3 -c "import platform; print(f'System: {platform.system()}, Machine: {platform.machine()}')"
```

Expected output:
- 64-bit: `System: Linux, Machine: aarch64`
- 32-bit: `System: Linux, Machine: armv7l`

## Example Applications

### Real-time Audio Processing

TEN VAD is ideal for Raspberry Pi projects including:
- Voice-controlled IoT devices
- Smart home voice assistants
- Edge AI voice interfaces
- Embedded speech recognition systems
- Audio surveillance and monitoring

### Integration with Audio Hardware

Works with common Raspberry Pi audio interfaces:
- USB microphones
- USB audio adapters
- Raspberry Pi HAT audio boards (e.g., ReSpeaker)
- I2S audio interfaces

## Additional Resources

- [Main Documentation](README.md)
- [Python API Reference](include/ten_vad.py)
- [Performance Benchmarks](examples/plot_pr_curves.py)
- [GitHub Issues](https://github.com/TEN-framework/ten-vad/issues)

## Community

Join the TEN Framework community:
- [Discord](https://discord.gg/VnPftUzAMJ)
- [GitHub Discussions](https://github.com/TEN-framework/ten-vad/discussions/)

## License

This project is licensed under Apache 2.0 with certain conditions. See the [LICENSE](LICENSE) file for details.
