#!/bin/bash
#
#  Copyright © 2025 Agora
#  This file is part of TEN Framework, an open source project.
#  Licensed under the Apache License, Version 2.0, with certain conditions.
#  Refer to the "LICENSE" file in the root directory for more information.
#
set -euo pipefail

echo "==================================="
echo "TEN VAD - Raspberry Pi Build Script"
echo "==================================="
echo ""

# Detect ARM architecture
machine=$(uname -m)
case $machine in
    aarch64|armv8l|arm64)
        arch="aarch64"
        ort_arch="aarch64"
        echo "✓ Detected 64-bit ARM architecture (Raspberry Pi 3/4/5)"
        ;;
    armv7l|armv7|armhf)
        echo "ERROR: ARMv7 (32-bit) is not supported for ONNX Runtime build"
        echo "Please use a 64-bit Raspberry Pi OS for best compatibility"
        exit 1
        ;;
    *)
        echo "ERROR: Unsupported architecture: $machine"
        echo "This script is designed for Raspberry Pi ARM64 systems"
        exit 1
        ;;
esac

# Check for ONNX Runtime path argument
if [[ "$#" -ge 2 && "$1" == "--ort-path" ]]; then
    ORT_ROOT="$2"
    echo "✓ Using provided ONNX Runtime at: $ORT_ROOT"
else
    # Download ONNX Runtime if not provided
    ORT_VERSION="1.17.1"
    ORT_DIR="onnxruntime-linux-${ort_arch}-${ORT_VERSION}"
    ORT_ROOT="$(pwd)/${ORT_DIR}"

    if [[ ! -d "$ORT_ROOT" ]]; then
        echo ""
        echo "ONNX Runtime not found. Downloading..."
        echo "Version: $ORT_VERSION"
        echo "Architecture: $ort_arch"

        ORT_URL="https://github.com/microsoft/onnxruntime/releases/download/v${ORT_VERSION}/${ORT_DIR}.tgz"

        echo "Downloading from: $ORT_URL"
        wget -q --show-progress "$ORT_URL" || {
            echo "ERROR: Failed to download ONNX Runtime"
            echo "Please download manually from:"
            echo "  https://github.com/microsoft/onnxruntime/releases"
            echo "And run: $0 --ort-path /path/to/onnxruntime"
            exit 1
        }

        echo "Extracting..."
        tar -xzf "${ORT_DIR}.tgz"
        rm "${ORT_DIR}.tgz"
        echo "✓ ONNX Runtime downloaded and extracted"
    else
        echo "✓ Using cached ONNX Runtime at: $ORT_ROOT"
    fi
fi

# Validate ONNX Runtime directory
if [[ ! -d "$ORT_ROOT" || ! -d "$ORT_ROOT/lib" || ! -d "$ORT_ROOT/include" ]]; then
    echo "ERROR: Invalid ONNX Runtime directory: $ORT_ROOT"
    echo "Expected structure with lib/ and include/ directories"
    exit 1
fi

echo ""
echo "Building TEN VAD..."

build_dir="build-linux/${arch}"
rm -rf "$build_dir"
mkdir -p "$build_dir"
cd "$build_dir"

# Build
echo "Running CMake..."
cmake ../../ -DORT_ROOT="$ORT_ROOT"

echo "Compiling..."
cmake --build . --config Release

echo ""
echo "✓ Build complete!"
echo ""

# Run demo
echo "Running demo with test audio..."
ln -sf ../../../src/onnx_model/ .
export LD_LIBRARY_PATH="${ORT_ROOT}/lib:${LD_LIBRARY_PATH:-}"
./ten_vad_demo ../../../examples/s0724-s0730.wav out.txt

echo ""
echo "======================================"
echo "SUCCESS! 🎉"
echo "======================================"
echo ""
echo "Library built: ${build_dir}/libten_vad.so"
echo "Demo output: ${build_dir}/out.txt"
echo ""
echo "To use the library:"
echo "  export LD_LIBRARY_PATH=${ORT_ROOT}/lib:\$LD_LIBRARY_PATH"
echo "  export LD_LIBRARY_PATH=$(pwd):\$LD_LIBRARY_PATH"
echo ""

cd ../../
