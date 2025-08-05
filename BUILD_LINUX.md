# Building async-profiler with NATS Support on Linux

This guide shows how to build async-profiler with NATS support on Linux systems.

## Prerequisites

### System Requirements
- Linux (Ubuntu, CentOS, RHEL, Fedora, etc.)
- Java 8 or higher
- C++ compiler (GCC 4.8+ or Clang 3.3+)
- Make
- Git

### Install Java
```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install openjdk-8-jdk

# CentOS/RHEL/Fedora
sudo yum install java-1.8.0-openjdk-devel
# or
sudo dnf install java-1.8.0-openjdk-devel

# Set JAVA_HOME
export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64  # Adjust path as needed
```

## Install NATS Dependencies

### Ubuntu/Debian
```bash
sudo apt-get update
sudo apt-get install libnats-dev libprotobuf-c-dev build-essential
```

### CentOS/RHEL/Fedora
```bash
# CentOS/RHEL 7
sudo yum install nats-c-devel protobuf-c-devel gcc-c++ make

# CentOS/RHEL 8+, Fedora
sudo dnf install nats-c-devel protobuf-c-devel gcc-c++ make
```

### Building from Source (if packages not available)
```bash
# Install build dependencies
sudo apt-get install cmake autoconf libtool pkg-config

# Build NATS C client
git clone https://github.com/nats-io/nats.c.git
cd nats.c
mkdir build && cd build
cmake .. -DNATS_BUILD_STREAMING=OFF
make && sudo make install

# Build Protocol Buffers C
git clone https://github.com/protobuf-c/protobuf-c.git
cd protobuf-c
./autogen.sh
./configure
make && sudo make install

# Update library cache
sudo ldconfig
```

## Build async-profiler

### Clone the Repository
```bash
git clone https://github.com/async-profiler/async-profiler.git
cd async-profiler
```

### Build with NATS Support
```bash
# Build with NATS support (default)
make NATS_SUPPORT=ON

# Or simply
make
```

### Build without NATS Support
```bash
make NATS_SUPPORT=OFF
```

### Verify Build
```bash
# Check if NATS symbols are present
nm build/lib/libasyncProfiler.so | grep -i nats

# Check library dependencies
ldd build/lib/libasyncProfiler.so | grep nats

# Test the binary
./build/bin/asprof --help
```

## Usage

### Basic Profiling
```bash
# Profile a Java process
./build/bin/asprof -d 30 -e cpu -o jfr -f profile.jfr <pid>

# Profile with specific events
./build/bin/asprof -d 30 -e alloc -o jfr -f alloc.jfr <pid>
```

### NATS Streaming
```bash
# Start NATS server (if not already running)
nats-server &

# Stream profiling data to NATS
./build/bin/asprof -d 30 -e cpu -o jfr \
    --nats=nats://localhost:4222 \
    --natssubject=profiler.jfr \
    <pid>

# Using environment variables
export ASPROF_NATS_URL=nats://localhost:4222
export ASPROF_NATS_SUBJECT=profiler.jfr
./build/bin/asprof -d 30 -e cpu -o jfr <pid>
```

### Subscribe to NATS Data
```bash
# In another terminal, subscribe to the profiling data
nats sub "profiler.jfr" --raw > received_profile.jfr
```

## Troubleshooting

### NATS Libraries Not Found
```bash
# Check if NATS libraries are installed
pkg-config --exists nats && echo "NATS found" || echo "NATS not found"

# Check library locations
find /usr -name "libnats*" 2>/dev/null
find /usr/local -name "libnats*" 2>/dev/null
```

### Build Errors
```bash
# Clean and rebuild
make clean
make NATS_SUPPORT=ON

# Check compiler version
gcc --version
g++ --version
```

### Runtime Errors
```bash
# Check library dependencies
ldd build/lib/libasyncProfiler.so

# Check if NATS server is running
curl http://localhost:8222/healthz
```

## Deployment

### Files to Deploy
```
build/
├── bin/
│   ├── asprof          # Main profiler binary
│   └── jfrconv         # JFR converter tool
├── lib/
│   └── libasyncProfiler.so  # Native library
└── jar/
    ├── async-profiler.jar      # Java API
    └── jfr-converter.jar       # JFR converter
```

### Target System Requirements
- Same Linux distribution or compatible
- NATS libraries installed (if using NATS features)
- Java 8+ (for profiling Java applications)

## Notes

- The Linux build creates `.so` files instead of `.dylib` files
- Library paths are automatically detected using standard Linux conventions
- The build system automatically detects NATS libraries via pkg-config or manual search
- If NATS libraries are not found, the build continues without NATS support 