#!/bin/bash
#
#  Copyright © 2025 Agora
#  This file is part of TEN Framework, an open source project.
#  Licensed under the Apache License, Version 2.0, with certain conditions.
#  Refer to the "LICENSE" file in the root directory for more information.
#
set -euo pipefail

# Detect ARM architecture
machine=$(uname -m)
case $machine in
    aarch64|armv8l|arm64)
        arch=arm64
        echo "Detected 64-bit ARM architecture (Raspberry Pi 3/4/5)"
        ;;
    armv7l|armv7|armhf)
        arch=armv7
        echo "Detected 32-bit ARM architecture (Raspberry Pi 2/3)"
        ;;
    *)
        echo "Error: Unsupported architecture: $machine"
        echo "This script is designed for Raspberry Pi ARM systems"
        exit 1
        ;;
esac

build_dir=build-linux/$arch
rm -rf $build_dir
mkdir -p $build_dir
cd $build_dir

# Step 1: Build the demo
echo "Building TEN VAD demo for $arch..."
cmake ../../
cmake --build . --config Release

# Step 2: Run the demo
echo "Running TEN VAD demo..."
export LD_LIBRARY_PATH=../../../lib/Linux/$arch
./ten_vad_demo ../../s0724-s0730.wav out.txt

echo ""
echo "Success! VAD results saved to: build-linux/$arch/out.txt"
echo ""

cd ../../
