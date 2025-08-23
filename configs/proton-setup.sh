#!/bin/bash

# Proton Setup for Lutris Gaming
# This script installs and configures Proton for better Windows game compatibility

echo "Setting up Proton for Lutris gaming..."

PROTON_DIR="$HOME/.local/share/Steam/steamapps/common"
LUTRIS_RUNNERS="$HOME/.local/share/lutris/runners"

# Create necessary directories
mkdir -p "$HOME/.local/share/Steam/steamapps/common"
mkdir -p "$HOME/.local/share/lutris/runners/wine"

# Download and install Proton GE (Community version)
echo "Downloading Proton GE-Latest..."
cd /tmp

# Get latest Proton GE release
PROTON_VERSION=$(curl -s https://api.github.com/repos/GloriousEggroll/proton-ge-custom/releases/latest | grep "tag_name" | cut -d '"' -f 4)
PROTON_URL="https://github.com/GloriousEggroll/proton-ge-custom/releases/download/$PROTON_VERSION/$PROTON_VERSION.tar.gz"

echo "Downloading Proton GE $PROTON_VERSION..."
wget -O proton-ge.tar.gz "$PROTON_URL" || {
    echo "Failed to download Proton GE, trying alternative method..."
    # Fallback to a known working version
    wget -O proton-ge.tar.gz "https://github.com/GloriousEggroll/proton-ge-custom/releases/download/GE-Proton8-32/GE-Proton8-32.tar.gz"
}

if [ -f "proton-ge.tar.gz" ]; then
    echo "Extracting Proton GE..."
    tar -xzf proton-ge.tar.gz -C "$PROTON_DIR"
    
    # Find extracted directory name
    PROTON_FOLDER=$(ls "$PROTON_DIR" | grep -E "^(GE-Proton|Proton)" | head -1)
    
    if [ -n "$PROTON_FOLDER" ]; then
        echo "Proton installed at: $PROTON_DIR/$PROTON_FOLDER"
        
        # Create symlink for Lutris
        ln -sf "$PROTON_DIR/$PROTON_FOLDER" "$LUTRIS_RUNNERS/wine/proton-ge"
        
        # Create Lutris runner configuration
        cat > "$HOME/.local/share/lutris/runners/wine/proton-ge.yml" << EOF
wine:
  version: "proton-ge"
  arch: "win64"
  esync: true
  fsync: true
  dxvk: true
  vkd3d: true
  fsr: true
  gamescope: false
EOF
        
        echo "Proton GE configured for Lutris successfully!"
    else
        echo "Failed to find extracted Proton folder"
    fi
else
    echo "Failed to download Proton GE"
fi

# Configure environment for Proton
echo "Configuring Proton environment..."
cat >> "$HOME/.profile" << 'EOF'

# Proton configuration
export PROTON_USE_WINED3D=0
export PROTON_NO_D3D11=0
export PROTON_NO_D3D10=0
export PROTON_FORCE_LARGE_ADDRESS_AWARE=1
export PROTON_USE_DXVK=1
export PROTON_LOG=1
export WINEDLLOVERRIDES="dxgi=n,b;d3d11=n,b;d3d10=n,b;d3d9=n,b"
EOF

# Clean up
rm -f /tmp/proton-ge.tar.gz

echo "Proton setup completed!"
echo "To use Proton in Lutris:"
echo "1. Open Lutris"
echo "2. Go to Preferences > Runners > Wine"
echo "3. Select 'proton-ge' from the Wine version dropdown"
echo "4. Configure your games to use Proton runner"