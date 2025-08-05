#!/bin/bash

# Test script for NATS functionality in async-profiler
# This script demonstrates how to use the NATS integration

set -e

echo "=== Async-Profiler NATS Integration Test ==="
echo

# Check if NATS libraries are available
echo "1. Checking NATS library availability..."
if pkg-config --exists nats 2>/dev/null; then
    echo "✅ NATS libraries found via pkg-config"
    NATS_AVAILABLE=true
elif find /usr/local/lib /usr/lib /usr/lib64 -name "libnats.*" 2>/dev/null | grep -q .; then
    echo "✅ NATS libraries found in system directories"
    NATS_AVAILABLE=true
else
    echo "❌ NATS libraries not found"
    echo "   To install NATS libraries:"
    echo "   - Ubuntu/Debian: sudo apt-get install libnats-dev libprotobuf-c-dev"
    echo "   - CentOS/RHEL: sudo yum install nats-c-devel protobuf-c-devel"
    echo "   - Or build from source: https://github.com/nats-io/nats.c"
    NATS_AVAILABLE=false
fi

echo

# Test building with NATS support
echo "2. Testing build with NATS support..."
if [ "$NATS_AVAILABLE" = true ]; then
    echo "Building with NATS support enabled..."
    make clean
    make NATS_SUPPORT=ON
    echo "✅ Build with NATS support successful"
else
    echo "Building without NATS support (libraries not available)..."
    make clean
    make NATS_SUPPORT=OFF
    echo "✅ Build without NATS support successful"
fi

echo

# Test the binary
echo "3. Testing built binary..."
if [ -f "./build/bin/asprof" ]; then
    echo "✅ Binary built successfully"
    echo "Binary location: ./build/bin/asprof"
    echo "Binary size: $(ls -lh ./build/bin/asprof | awk '{print $5}')"
else
    echo "❌ Binary not found"
    exit 1
fi

echo

# Show usage examples
echo "4. Usage Examples:"
echo

echo "=== Basic Usage ==="
echo "# Start profiling and stream to NATS"
echo "./build/bin/asprof start -e cpu -o jfr --nats=nats://localhost:4222 --natssubject=profiler.jfr <pid>"
echo

echo "# Using environment variables"
echo "export ASPROF_NATS_URL=nats://localhost:4222"
echo "export ASPROF_NATS_SUBJECT=profiler.jfr"
echo "./build/bin/asprof start -e cpu -o jfr <pid>"
echo

echo "# Stop profiling"
echo "./build/bin/asprof stop <pid>"
echo

echo "# Collect for specific duration"
echo "./build/bin/asprof -d 30 -e cpu -o jfr --nats=nats://localhost:4222 --natssubject=profiler.jfr <pid>"
echo

echo "=== NATS Configuration ==="
echo "Command-line options:"
echo "  --nats=URL         NATS server URL (e.g., nats://localhost:4222)"
echo "  --natssubject=SUBJ NATS subject to publish to (e.g., profiler.jfr)"
echo "  --natscreds=FILE   NATS credentials file (optional)"
echo

echo "Environment variables:"
echo "  ASPROF_NATS_URL     NATS server URL"
echo "  ASPROF_NATS_SUBJECT NATS subject to publish to"
echo "  ASPROF_NATS_CREDS   NATS credentials file"
echo

echo "=== Testing NATS Connection ==="
echo "To test the NATS integration:"
echo "1. Start a NATS server:"
echo "   docker run -p 4222:4222 nats:latest"
echo
echo "2. Start a NATS subscriber to receive JFR data:"
echo "   nats-sub profiler.jfr"
echo
echo "3. Run async-profiler with NATS:"
echo "   ./build/bin/asprof -d 10 -e cpu -o jfr --nats=nats://localhost:4222 --natssubject=profiler.jfr <pid>"
echo

echo "=== Troubleshooting ==="
echo "If NATS connection fails:"
echo "- Check NATS server is running: curl http://localhost:8222/healthz"
echo "- Verify NATS URL and subject are correct"
echo "- Check firewall settings"
echo "- Profiler will fallback to file output if NATS is unavailable"
echo "- On Linux, ensure NATS libraries are installed: ldd build/lib/libasyncProfiler.so"
echo

echo "=== Build Options ==="
echo "To build with NATS support:"
echo "  make NATS_SUPPORT=ON"
echo
echo "To build without NATS support:"
echo "  make NATS_SUPPORT=OFF"
echo

echo "✅ Test script completed successfully!" 