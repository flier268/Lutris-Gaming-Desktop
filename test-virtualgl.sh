#!/bin/bash

# Test VirtualGL installation and GPU acceleration

echo "=== VirtualGL GPU Acceleration Test ==="

echo "1. Checking VirtualGL installation..."
docker exec lutris-gaming-desktop which vglrun

echo "2. Testing GPU access..."
docker exec lutris-gaming-desktop nvidia-smi

echo "3. Testing VirtualGL with glxinfo..."
docker exec lutris-gaming-desktop bash -c "export DISPLAY=:1 && export VGL_DISPLAY=:0.0 && vglrun glxinfo | head -20"

echo "4. Testing OpenGL rendering..."
docker exec lutris-gaming-desktop bash -c "export DISPLAY=:1 && export VGL_DISPLAY=:0.0 && vglrun glxgears -info"

echo "5. Starting Lutris with VirtualGL..."
docker exec lutris-gaming-desktop bash -c "export DISPLAY=:1 && export VGL_DISPLAY=:0.0 && vglrun /usr/games/lutris --help"

echo "=== Test Complete ==="