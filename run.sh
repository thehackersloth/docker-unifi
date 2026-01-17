#!/bin/bash
# Run script for UniFi Network Controller Docker container

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DATA_DIR="$SCRIPT_DIR/data"

# Create data directories
mkdir -p "$DATA_DIR"/{unifi,mongodb,logs}

# Build the image
echo "Building UniFi Docker image..."
docker build -t unifi-controller "$SCRIPT_DIR"

# Stop and remove existing container if running
docker stop unifi-controller 2>/dev/null || true
docker rm unifi-controller 2>/dev/null || true

# Run container
echo "Starting UniFi container..."
docker run -d \
    --name unifi-controller \
    --hostname unifi-controller \
    -e TZ="${TZ:-America/New_York}" \
    -v "$DATA_DIR/unifi:/var/lib/unifi" \
    -v "$DATA_DIR/mongodb:/var/lib/mongodb" \
    -v "$DATA_DIR/logs:/var/log/unifi" \
    -p 8080:8080 \
    -p 8443:8443 \
    -p 8880:8880 \
    -p 8843:8843 \
    -p 6789:6789 \
    -p 3478:3478/udp \
    -p 10001:10001/udp \
    --restart unless-stopped \
    unifi-controller

echo ""
echo "Container started. Checking status..."
sleep 3
docker ps --filter name=unifi-controller

echo ""
echo "UniFi will be available at: https://localhost:8443"
echo "To view logs: docker logs -f unifi-controller"
