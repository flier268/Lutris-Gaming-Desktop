#!/bin/bash

# Install additional Chinese input method tables for IBus

echo "Installing additional Chinese input method tables..."

# Install ibus-table-chinese from universe repository if available
apt-cache search ibus-table-chinese > /dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "Installing ibus-table-chinese..."
    sudo apt-get update && sudo apt-get install -y ibus-table-chinese
else
    echo "ibus-table-chinese not available, installing alternative tables..."
    
    # Install alternative Chinese input tables
    sudo apt-get update && sudo apt-get install -y \
        ibus-table-wubi \
        ibus-table-cangjie \
        ibus-table-quick \
        2>/dev/null || echo "Some table packages may not be available"
fi

# Configure IBus to use Chinese input methods
echo "Configuring IBus Chinese input methods..."

# Create IBus configuration directory
mkdir -p ~/.config/ibus

# Set IBus configuration
cat > ~/.config/ibus/ibus-chinese.conf << 'EOF'
# IBus Chinese Configuration
export GTK_IM_MODULE=ibus
export QT_IM_MODULE=ibus  
export XMODIFIERS=@im=ibus

# Start ibus-daemon with Chinese support
ibus-daemon -drx &
EOF

echo "IBus Chinese configuration completed!"
echo "Restart IBus or logout/login to apply changes."