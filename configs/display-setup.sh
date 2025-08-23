#!/bin/bash

# Display and Resolution Setup Script

echo "Setting up display configuration..."

# Create custom xorg.conf for better resolution support
mkdir -p /etc/X11/xorg.conf.d

# Configure virtual display with EDID support
cat > /etc/X11/xorg.conf.d/10-vnc-display.conf << 'EOF'
Section "Monitor"
    Identifier "VNC-0"
    VendorName "TigerVNC"
    ModelName "Virtual Display"
    HorizSync 30-70
    VertRefresh 50-75
    Option "DPMS" "false"
    
    # Standard resolutions
    Modeline "1920x1080" 148.50 1920 2008 2052 2200 1080 1084 1089 1125 +hsync +vsync
    Modeline "1680x1050" 146.25 1680 1784 1960 2240 1050 1053 1059 1089 -hsync +vsync
    Modeline "1600x1200" 162.00 1600 1664 1856 2160 1200 1201 1204 1250 +hsync +vsync
    Modeline "1440x900" 106.50 1440 1528 1672 1904 900 903 909 934 -hsync +vsync
    Modeline "1366x768" 85.50 1366 1436 1579 1792 768 771 774 798 +hsync +vsync
    Modeline "1280x1024" 108.00 1280 1328 1440 1688 1024 1025 1028 1066 +hsync +vsync
    Modeline "1280x720" 74.25 1280 1390 1430 1650 720 725 730 750 +hsync +vsync
    Modeline "1024x768" 65.00 1024 1048 1184 1344 768 771 777 806 -hsync -vsync
EndSection

Section "Screen"
    Identifier "Screen0"
    Monitor "VNC-0"
    DefaultDepth 24
    SubSection "Display"
        Depth 24
        Modes "1920x1080" "1680x1050" "1600x1200" "1440x900" "1366x768" "1280x1024" "1280x720" "1024x768"
    EndSubSection
EndSection
EOF

# Set environment variables for better display detection
export DISPLAY=:0
export SDL_VIDEODRIVER=x11
export SDL_VIDEO_X11_VISUALID=
export LIBGL_ALWAYS_INDIRECT=0

# Add resolution switching support
if command -v xrandr >/dev/null 2>&1; then
    echo "Available display modes:"
    xrandr
    
    # Ensure all modes are properly registered
    xrandr --output VNC-0 --mode 1920x1080 --rate 60
fi

echo "Display configuration completed"