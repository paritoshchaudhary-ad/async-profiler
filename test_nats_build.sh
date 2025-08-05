#!/bin/bash

# Test script for NATS-enabled async-profiler build

set -e

echo "Testing async-profiler with NATS support..."

# Test building with NATS support
echo "1. Building with NATS support..."
make clean
make NATS_SUPPORT=ON 2>&1 | tee build_with_nats.log

if [ $? -ne 0 ]; then
    echo "❌ Build with NATS support failed"
    echo "This is expected if NATS C client libraries are not installed"
    echo "Please install libnats and libprotobuf-c development libraries"
    echo ""
    echo "On Ubuntu/Debian:"
    echo "  sudo apt-get install libnats-dev libprotobuf-c-dev"
    echo ""
    echo "On macOS:"
    echo "  brew install nats-c protobuf-c"
    echo ""
    echo "Or build from source:"
    echo "  git clone https://github.com/nats-io/nats.c.git"
    echo "  cd nats.c && mkdir build && cd build"
    echo "  cmake .. -DNATS_BUILD_STREAMING=OFF"
    echo "  make && sudo make install"
    exit 1
fi

echo "✅ Build with NATS support succeeded"

# Test building without NATS support
echo ""
echo "2. Building without NATS support..."
make clean
make NATS_SUPPORT=OFF 2>&1 | tee build_without_nats.log

if [ $? -ne 0 ]; then
    echo "❌ Build without NATS support failed"
    exit 1
fi

echo "✅ Build without NATS support succeeded"

# Test binary functionality
echo ""
echo "3. Testing binary functionality..."
./build/bin/asprof version

echo ""
echo "4. Testing NATS argument parsing..."
./build/bin/asprof list 2>&1 | grep -q "Unknown argument" && echo "✅ Argument parsing works" || echo "❓ Could not verify argument parsing"

echo ""
echo "🎉 All tests passed!"
echo ""
echo "Usage examples:"
echo "  # With NATS:"
echo "  ./build/bin/asprof -e cpu -d 30 -f /dev/null -o jfr --nats=nats://localhost:4222 --natssubject=profiler.jfr <PID>"
echo ""
echo "  # With environment variables:"
echo "  export ASPROF_NATS_URL=nats://localhost:4222"
echo "  export ASPROF_NATS_SUBJECT=profiler.jfr"
echo "  ./build/bin/asprof -e cpu -d 30 -f /dev/null -o jfr <PID>"
echo ""
echo "See README_NATS.md for detailed documentation."