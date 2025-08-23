#!/bin/bash

# Lutris Gaming Desktop Build Script
# Updates the Docker image after configuration changes

echo "Building Lutris Gaming Desktop Docker image..."

# Method 1: Build with docker-compose (recommended)
echo "=== Using docker-compose (recommended) ==="
echo "docker compose build --no-cache"
echo

# Method 2: Direct Docker build
echo "=== Using direct Docker build ==="
echo "docker build --target final -t lutris-gaming-desktop:latest ."
echo

# Method 3: Incremental build (faster for small changes)
echo "=== Incremental build (faster for small changes) ==="
echo "docker build -t lutris-gaming-desktop:latest ."
echo

echo "After building, restart the container:"
echo "docker compose down && docker compose up -d"
echo

echo "Choose your preferred method above and run the command."