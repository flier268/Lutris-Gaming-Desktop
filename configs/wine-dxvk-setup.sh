#!/bin/bash

# Wine DXVK Setup for Better Gaming Performance
# This script configures Wine with DXVK for better DirectX 11/12 support

echo "Configuring Wine for gaming with DXVK support..."

export WINEARCH=win64
export WINEPREFIX=$HOME/.wine

# Ensure Wine is initialized
if [ ! -d "$WINEPREFIX" ]; then
    echo "Initializing Wine..."
    wineboot --init
    sleep 5
fi

# Configure Wine for gaming
echo "Configuring Wine registry for gaming..."
cat > /tmp/gaming.reg << 'EOF'
Windows Registry Editor Version 5.00

[HKEY_CURRENT_USER\Software\Wine\Direct3D]
"DirectDrawRenderer"="opengl"
"VideoMemorySize"="2048"
"OffscreenRenderingMode"="fbo"
"RenderTargetLockMode"="disabled"
"Multisampling"="enabled"

[HKEY_CURRENT_USER\Software\Wine\DirectInput]
"MouseWarpOverride"="enable"

[HKEY_CURRENT_USER\Software\Wine\X11 Driver]
"GrabFullscreen"="N"
"Managed"="N"
"Decorated"="Y"
"UseTakeFocus"="N"
"ScreenDepth"="24"
"ClientSideGraphics"="Y"

[HKEY_CURRENT_USER\Software\Wine\Explorer]
"Desktop"=""

[HKEY_CURRENT_USER\Software\Wine\Explorer\Desktops]
""=""

[HKEY_CURRENT_USER\Software\Wine\Direct3D]
"MaxVersionGL"=dword:00040005
"renderer"="vulkan"
EOF

wine regedit /tmp/gaming.reg

# Install DXVK if available
if command -v setup_dxvk.sh &> /dev/null; then
    echo "Installing DXVK..."
    setup_dxvk.sh install
else
    echo "DXVK not available, using Wine's DirectX implementation"
fi

# Configure Wine DLL overrides for gaming (non-interactive)
echo "Configuring DLL overrides..."
# Don't launch winecfg GUI, just apply registry settings

# Create gaming environment variables
echo "Setting gaming environment variables..."
cat > "$HOME/.gaming-env" << 'EOF'
# Gaming Resolution Environment (no virtual desktop for better fullscreen support)
export WINEDEBUG=-all
export __GL_SYNC_TO_VBLANK=1
export PROTON_USE_WINED3D=0
export PROTON_NO_D3D11=0
export DXVK_HUD=0
export MANGOHUD=0

# DirectX and resolution handling
export WINE_D3D_CONFIG="renderer=vulkan"
export __GL_SHADER_DISK_CACHE=1
export __GL_THREADED_OPTIMIZATIONS=1
export MESA_GL_VERSION_OVERRIDE=4.5
export LIBGL_ALWAYS_INDIRECT=0

# SDL resolution support
export SDL_VIDEODRIVER=x11
export SDL_VIDEO_FULLSCREEN_HEAD=0
export SDL_VIDEO_CENTERED=1

# DirectX resolution support
export WINEDLLOVERRIDES="d3d11=n,b;dxgi=n,b"
EOF

# Source the gaming environment
source "$HOME/.gaming-env"

echo "Wine gaming configuration completed!"