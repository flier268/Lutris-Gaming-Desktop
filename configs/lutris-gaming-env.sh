#!/bin/bash

# Lutris Gaming Environment Configuration
# This script sets up optimal environment variables for gaming in Docker

echo "Configuring Lutris gaming environment..."

# Detect the actual display server
ACTUAL_DISPLAY=$(ps aux | grep Xorg | grep -v grep | sed -n 's/.*Xorg \(:[0-9]*\).*/\1/p' | head -1)
if [ -n "$ACTUAL_DISPLAY" ]; then
    export DISPLAY="$ACTUAL_DISPLAY"
    echo "Using DISPLAY=$DISPLAY"
fi

# Desktop environment detection variables for Lutris
export DESKTOP_SESSION="xfce"
export XDG_CURRENT_DESKTOP="XFCE"
export XDG_SESSION_DESKTOP="xfce"
export XDG_SESSION_TYPE="x11"
export GDMSESSION="xfce"

# Additional session environment
export XDG_SESSION_CLASS="user"
export XDG_SEAT="seat0"
export XDG_VTNR="1"

# GPU and graphics optimization
export __GL_SYNC_TO_VBLANK=0
export __GL_SHADER_DISK_CACHE=1
export __GL_SHADER_DISK_CACHE_PATH=$HOME/.cache/nvidia
export __GL_THREADED_OPTIMIZATIONS=1
export MESA_GL_VERSION_OVERRIDE=4.5

# NVIDIA specific optimizations
export __GL_FSAA_MODE=0
export __GL_LOG_MAX_ANISO=0
export __GL_SYNC_DISPLAY_DEVICE=$DISPLAY

# Vulkan configuration
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/nvidia_icd.json
export VK_LAYER_PATH=/usr/share/vulkan/explicit_layer.d

# Gaming performance
export WINE_CPU_TOPOLOGY=4:2
export WINEDLLOVERRIDES="winemenubuilder.exe=d"

# Create necessary directories
mkdir -p $HOME/.cache/nvidia
mkdir -p $HOME/.cache/mesa_shader_cache
mkdir -p $HOME/.cache/lutris

# Set permissions
chmod 755 $HOME/.cache/nvidia
chmod 755 $HOME/.cache/mesa_shader_cache
chmod 755 $HOME/.cache/lutris

echo "Gaming environment configured successfully"
echo "Display: $DISPLAY"
echo "GPU Cache: $__GL_SHADER_DISK_CACHE_PATH"