# ARM64 Library Directory

This directory is for the ARM64/aarch64 build of TEN VAD (Raspberry Pi 3/4/5, etc.).

## Building the Library

The prebuilt Android ARM libraries have page alignment issues on standard Linux ARM systems.
You must build from source using ONNX Runtime.

### Quick Start

```bash
cd examples_onnx
./build-and-deploy-raspberry-pi.sh
```

### Copy the Built Library

After building, copy the library here:

```bash
cp examples_onnx/build-linux/aarch64/libten_vad.so lib/Linux/arm64/
```

### Complete Instructions

See [RASPBERRY_PI.md](../../../RASPBERRY_PI.md) for detailed build instructions and troubleshooting.

## Why Build from Source?

Android ARM libraries use 4KB page alignment, while standard Linux ARM systems (including Raspberry Pi OS) typically use 64KB page alignment. This causes the error:

```
ELF load command address/offset not page-aligned
```

Building with ONNX Runtime creates a native Linux ARM64 library with correct page alignment.
