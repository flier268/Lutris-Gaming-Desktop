#!/bin/bash

# IBus setup script for Chinese input

# Create ibus config directory
mkdir -p ~/.config/ibus

# Configure ibus
cat > ~/.config/ibus/ibus.conf << 'EOF'
# IBus configuration for Chinese input

# Enable ibus
export GTK_IM_MODULE=ibus
export QT_IM_MODULE=ibus
export XMODIFIERS=@im=ibus

# Start ibus daemon
ibus-daemon -drx
EOF

# Make executable
chmod +x ~/.config/ibus/ibus.conf