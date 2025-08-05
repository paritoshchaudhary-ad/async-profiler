# Async-Profiler with NATS Support

This fork of async-profiler adds support for streaming JFR (Java Flight Recorder) data to NATS instead of writing to local filesystem.

## Features

- Stream JFR profiling data directly to NATS server
- Configurable via command-line arguments or environment variables
- Fallback to file-based output if NATS connection fails
- Optional - can be disabled at compile time

## Requirements

To build with NATS support, you need:
- NATS C client library (`libnats`)
- Protocol Buffers C library (`libprotobuf-c`)

### Installing Dependencies

#### Ubuntu/Debian
```bash
sudo apt-get update
sudo apt-get install libnats-dev libprotobuf-c-dev
```

#### CentOS/RHEL/Fedora
```bash
# Install from package manager or build from source
# NATS C client: https://github.com/nats-io/nats.c
# Protocol Buffers C: https://github.com/protobuf-c/protobuf-c
```

#### macOS
```bash
brew install nats-c protobuf-c
```

#### Building from Source
```bash
# NATS C client
git clone https://github.com/nats-io/nats.c.git
cd nats.c
mkdir build && cd build
cmake .. -DNATS_BUILD_STREAMING=OFF
make && sudo make install

# Protocol Buffers C
git clone https://github.com/protobuf-c/protobuf-c.git
cd protobuf-c
./autogen.sh
./configure
make && sudo make install
```

## Building

### With NATS Support (default)
```bash
make
```

### Without NATS Support
```bash
make NATS_SUPPORT=OFF
```

## Usage

### Command Line Arguments

```bash
# Stream to NATS server
java -jar YourApp.jar &
./build/bin/asprof -e cpu -d 30 -f /dev/null -o jfr \
    --nats=nats://localhost:4222 \
    --natssubject=profiler.jfr \
    $PID
```

### Environment Variables

```bash
export ASPROF_NATS_URL="nats://localhost:4222"
export ASPROF_NATS_SUBJECT="profiler.jfr"
export ASPROF_NATS_CREDS="/path/to/nats.creds"  # optional

java -jar YourApp.jar &
./build/bin/asprof -e cpu -d 30 -f /dev/null -o jfr $PID
```

### Configuration Options

- `--nats=URL` or `ASPROF_NATS_URL`: NATS server URL (e.g., `nats://localhost:4222`)
- `--natssubject=SUBJECT` or `ASPROF_NATS_SUBJECT`: NATS subject to publish to (e.g., `profiler.jfr`)
- `--natscreds=FILE` or `ASPROF_NATS_CREDS`: NATS credentials file for authentication (optional)

### Example NATS Setup

1. Start NATS server:
```bash
nats-server
```

2. Subscribe to profiling data in another terminal:
```bash
nats sub "profiler.jfr" --raw > profiling_data.jfr
```

3. Run profiler:
```bash
java -jar YourApp.jar &
./build/bin/asprof -e cpu -d 30 -f /dev/null -o jfr \
    --nats=nats://localhost:4222 \
    --natssubject=profiler.jfr \
    $PID
```

## Notes

- When NATS is configured, the profiler will attempt to connect to NATS first
- If NATS connection fails, it falls back to file-based output with a warning
- JFR data streamed to NATS may not include some header patches (for compatibility with streaming)
- The `-f` argument is still required but can be set to `/dev/null` when using NATS

## Troubleshooting

### Build Issues
- Ensure NATS C client and protobuf-c development libraries are installed
- Try building without NATS support: `make NATS_SUPPORT=OFF`

### Runtime Issues
- Check NATS server is running and accessible
- Verify NATS URL and subject configuration
- Check logs for connection error messages
- Test NATS connection with `nats` CLI tool

### Performance Considerations
- NATS streaming adds network overhead compared to local file I/O
- Consider NATS server location and network latency
- Monitor NATS server performance under high profiling loads

## Integration Examples

### With Docker Compose
```yaml
version: '3.8'
services:
  nats:
    image: nats:latest
    ports:
      - "4222:4222"
  
  app:
    image: your-java-app
    environment:
      - ASPROF_NATS_URL=nats://nats:4222
      - ASPROF_NATS_SUBJECT=profiler.jfr
    volumes:
      - ./async-profiler:/profiler
```

### With Kubernetes
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: profiler-config
data:
  ASPROF_NATS_URL: "nats://nats-service:4222"
  ASPROF_NATS_SUBJECT: "profiler.jfr"
```