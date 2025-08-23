#!/bin/bash

# Lutris Gaming Desktop Startup Script

set -e

echo "Starting Lutris Gaming Desktop..."

# Set up environment
export USER=${USER:-gamer}
export HOME=/home/$USER
export DISPLAY=${DISPLAY:-:10}
export XDG_RUNTIME_DIR=/run/user/$(id -u)

# Chinese language and input method environment
export LANG=${LANG:-zh_TW.UTF-8}
export LANGUAGE=${LANGUAGE:-zh_TW:zh:en_US:en}
export LC_ALL=${LC_ALL:-zh_TW.UTF-8}
export GTK_IM_MODULE=fcitx5
export QT_IM_MODULE=fcitx5
export XMODIFIERS=@im=fcitx5
export INPUT_METHOD=fcitx5

# Desktop environment detection (for Lutris system info)
export DESKTOP_SESSION="xfce"
export XDG_CURRENT_DESKTOP="XFCE"
export XDG_SESSION_DESKTOP="xfce"
export XDG_SESSION_TYPE="x11"
export GDMSESSION="xfce"

# Create necessary directories
mkdir -p $HOME/.cache
mkdir -p $HOME/.config
mkdir -p $HOME/.local/share
mkdir -p $HOME/Games
mkdir -p $HOME/.config/fontconfig
mkdir -p $HOME/.config/fcitx5

# Create XDG runtime directory with proper permissions
sudo mkdir -p $XDG_RUNTIME_DIR
sudo chown $USER:$USER $XDG_RUNTIME_DIR
sudo chmod 700 $XDG_RUNTIME_DIR

# Fix permissions (ensure correct ownership and permissions)
sudo chown -R $USER:$USER $HOME
sudo chmod 755 $HOME
# Ensure common directories have correct permissions
chmod 755 $HOME/.cache $HOME/.config $HOME/.local 2>/dev/null || true

# Set up Chinese fonts
if [ ! -f "$HOME/.config/fontconfig/fonts.conf" ]; then
    echo "Setting up Chinese fonts..."
    cp /home/gamer/configs/fontconfig/fonts.conf $HOME/.config/fontconfig/
fi

# Ensure Taiwan NCHC mirror is configured (for runtime package installations)
if [ ! -f "/tmp/mirror-configured" ]; then
    echo "Configuring Taiwan NCHC mirror..."
    bash /home/gamer/configs/setup-mirror.sh
    touch /tmp/mirror-configured
fi

# Start D-Bus
if ! pgrep -x "dbus-daemon" > /dev/null; then
    echo "Starting D-Bus..."
    sudo service dbus start
fi

# Setup and start Chinese input method (Fcitx5)
echo "Setting up Chinese input method..."
if [ ! -f "$HOME/.config/fcitx5/profile" ]; then
    bash /home/gamer/configs/fcitx5-setup.sh
fi

# Start fcitx5 in background
if ! pgrep -x "fcitx5" > /dev/null; then
    echo "Starting Fcitx5..."
    fcitx5 -d --replace
fi

# Using system Lutris - no Flatpak configuration needed

# Verify system Lutris installation
if command -v /usr/games/lutris &> /dev/null; then
    echo "System Lutris found at /usr/games/lutris - ready to use"
else
    echo "Warning: System Lutris not found! Check Dockerfile installation."
fi

# Configure Wine (ensure proper permissions first)
if [ ! -d "$HOME/.wine" ]; then
    echo "Configuring Wine..."
    # Ensure home directory permissions are correct
    sudo chown -R $USER:$USER $HOME
    # Initialize Wine as the correct user
    WINEARCH=win64 WINEPREFIX=$HOME/.wine wineboot --init
    # Install common libraries (optional, can be skipped for faster startup)
    # winetricks -q corefonts vcrun2019 2>/dev/null || echo "Winetricks installation skipped"
    echo "Wine configured successfully"
fi

# Start xRDP service
echo "Starting xRDP service..."
# Remove stale PID file if it exists
sudo rm -f /var/run/xrdp/xrdp-sesman.pid

# Configure xRDP for high resolution gaming
echo "Configuring xRDP for gaming resolution..."
# Set up virtual display for gaming resolutions
export DISPLAY=${DISPLAY:-:10}

sudo service xrdp start

# Wait for xRDP to start and configure gaming environment
echo "Waiting for display server to initialize..."
sleep 10

# Configure gaming environment
source /home/gamer/configs/lutris-gaming-env.sh

# Configure xRDP for the user
if [ ! -f "$HOME/.xsession" ]; then
    echo "xfce4-session" > $HOME/.xsession
fi

# Create profile environment for desktop detection
cat > $HOME/.profile_gaming << 'EOF'
# Gaming environment for Lutris
export DESKTOP_SESSION="xfce"
export XDG_CURRENT_DESKTOP="XFCE"
export XDG_SESSION_DESKTOP="xfce"
export XDG_SESSION_TYPE="x11"
export GDMSESSION="xfce"
export XDG_SESSION_CLASS="user"
EOF

# Add gaming environment to bashrc (safer approach)
if [ ! -f "$HOME/.bashrc_gaming_added" ]; then
    echo "# Gaming environment for Lutris" >> $HOME/.bashrc
    echo "source /home/gamer/configs/lutris-gaming-env.sh 2>/dev/null || true" >> $HOME/.bashrc
    touch $HOME/.bashrc_gaming_added
fi

# Start Xfce session in the background for local display
if [ ! -z "$LOCAL_DISPLAY" ]; then
    echo "Starting local Xfce session..."
    startxfce4 &
fi

# Create desktop shortcuts
mkdir -p $HOME/Desktop

# Lutris shortcut (System version with gaming environment)
cat > $HOME/Desktop/Lutris.desktop << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Lutris 遊戲平台
Name[zh_TW]=Lutris 遊戲平台
Name[zh_CN]=Lutris 游戏平台
Comment=Gaming Platform
Comment[zh_TW]=遊戲平台
Comment[zh_CN]=游戏平台
Exec=bash -c 'source /home/gamer/configs/lutris-gaming-env.sh && /usr/games/lutris'
Icon=lutris
Terminal=false
Categories=Game;
EOF

# Terminal shortcut
cat > $HOME/Desktop/Terminal.desktop << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=終端機
Name[zh_TW]=終端機
Name[zh_CN]=终端
Comment=Terminal Emulator
Comment[zh_TW]=終端機模擬器
Comment[zh_CN]=终端模拟器
Exec=xfce4-terminal
Icon=utilities-terminal
Terminal=false
Categories=System;
EOF

# Input Method Settings shortcut
cat > $HOME/Desktop/InputMethod.desktop << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=輸入法設定
Name[zh_TW]=輸入法設定
Name[zh_CN]=输入法设置
Comment=Configure Input Method
Comment[zh_TW]=設定輸入法
Comment[zh_CN]=配置输入法
Exec=fcitx5-configtool
Icon=fcitx
Terminal=false
Categories=Settings;
EOF

chmod +x $HOME/Desktop/*.desktop

# Set up audio (PulseAudio)
if command -v pulseaudio &> /dev/null; then
    echo "Starting PulseAudio..."
    pulseaudio --start --exit-idle-time=-1 &
fi

echo "Lutris Gaming Desktop started successfully!"
echo "Connect via RDP to: localhost:3389"
echo "Username: $USER"
echo "Password: $PASSWORD"

# Keep the container running
while true; do
    # Check if xRDP is running
    if ! pgrep -x "xrdp" > /dev/null; then
        echo "xRDP stopped, restarting..."
        sudo rm -f /var/run/xrdp/xrdp-sesman.pid
        sudo service xrdp restart
    fi
    
    # Check if dbus is running
    if ! pgrep -x "dbus-daemon" > /dev/null; then
        echo "D-Bus stopped, restarting..."
        sudo service dbus restart
    fi
    
    # Check if fcitx5 is running
    if ! pgrep -x "fcitx5" > /dev/null; then
        echo "Fcitx5 stopped, restarting..."
        fcitx5 -d --replace
    fi
    
    sleep 30
done