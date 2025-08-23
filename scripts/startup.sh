#!/bin/bash

# Lutris Gaming Desktop Startup Script

# Don't exit on errors to prevent container restart loops
# set -e

# Prevent multiple instances of startup script
LOCK_FILE="/tmp/startup.lock"
if [ -f "$LOCK_FILE" ]; then
    EXISTING_PID=$(cat "$LOCK_FILE" 2>/dev/null)
    if [ -n "$EXISTING_PID" ] && kill -0 "$EXISTING_PID" 2>/dev/null; then
        echo "Startup script already running with PID $EXISTING_PID, exiting..."
        exit 0
    else
        echo "Removing stale lock file..."
        rm -f "$LOCK_FILE"
    fi
fi
echo $$ > "$LOCK_FILE"

# Cleanup lock file on exit
trap 'rm -f "$LOCK_FILE"; exit 0' EXIT TERM INT

echo "Starting Lutris Gaming Desktop..."

# Set up environment
export USER=${USER:-gamer}
export HOME=/home/$USER
export DISPLAY=${DISPLAY:-:0}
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

# Taiwan NCHC mirror already configured during Docker build
# Runtime mirror configuration is not needed
echo "Using pre-configured Taiwan NCHC mirror"

# Start D-Bus with proper environment
if ! pgrep -x "dbus-daemon" > /dev/null; then
    echo "Starting D-Bus..."
    sudo service dbus start
    sleep 2
fi

# Start user session D-Bus after VNC is running
start_user_dbus() {
    if [ -z "$DBUS_SESSION_BUS_ADDRESS" ]; then
        echo "Starting user D-Bus session..."
        export DISPLAY=":0"
        eval $(dbus-launch --sh-syntax --exit-with-session) 2>/dev/null || {
            echo "Warning: User D-Bus session failed to start"
            return 1
        }
        export DBUS_SESSION_BUS_ADDRESS
        export DBUS_SESSION_BUS_PID
    fi
}

# Setup and start Chinese input method (Fcitx5) with error handling
echo "Setting up Chinese input method..."
if [ ! -f "$HOME/.config/fcitx5/profile" ]; then
    bash /home/gamer/configs/fcitx5-setup.sh || echo "Warning: Fcitx5 setup failed, continuing..."
fi

# Start fcitx5 in background with retry mechanism
start_fcitx5() {
    local max_retries=3
    local retry=0
    
    while [ $retry -lt $max_retries ]; do
        if ! pgrep -x "fcitx5" > /dev/null; then
            echo "Starting Fcitx5 (attempt $((retry + 1))/$max_retries)..."
            # Kill any existing fcitx5 processes
            pkill -f fcitx5 2>/dev/null || true
            sleep 1
            
            # Start fcitx5 with error handling
            fcitx5 -d --replace 2>/dev/null || fcitx5 -d 2>/dev/null || {
                echo "Warning: Fcitx5 failed to start, continuing without input method..."
                break
            }
            sleep 2
            
            # Check if it started successfully
            if pgrep -x "fcitx5" > /dev/null; then
                echo "Fcitx5 started successfully"
                break
            fi
        else
            echo "Fcitx5 already running"
            break
        fi
        retry=$((retry + 1))
    done
}

start_fcitx5

# Using system Lutris - no Flatpak configuration needed

# Verify system Lutris installation
if command -v /usr/games/lutris &> /dev/null; then
    echo "System Lutris found at /usr/games/lutris - ready to use"
else
    echo "Warning: System Lutris not found! Check Dockerfile installation."
fi

# Configure Wine (ensure proper permissions first) with error handling
configure_wine() {
    if [ ! -d "$HOME/.wine" ]; then
        echo "Configuring Wine..."
        # Ensure home directory permissions are correct
        sudo chown -R $USER:$USER $HOME
        
        # Initialize Wine as the correct user with timeout
        echo "Initializing Wine..."
        timeout 60 bash -c 'WINEARCH=win64 WINEPREFIX=$HOME/.wine wineboot --init' || {
            echo "Warning: Wine initialization timed out or failed, continuing..."
            return 1
        }
        
        # Configure Wine for gaming (only if wine initialized successfully)
        if [ -d "$HOME/.wine" ]; then
            echo "Applying gaming optimizations to Wine..."
            bash /home/gamer/configs/wine-dxvk-setup.sh || echo "Warning: Wine gaming setup failed, continuing..."
        fi
        
        echo "Wine configuration completed"
    else
        echo "Wine already configured"
    fi
}

configure_wine &

# Setup VirtualGL for GPU acceleration
echo "Setting up VirtualGL..."
bash /home/gamer/configs/virtualgl-setup.sh

# Start VNC service
echo "Starting VNC server..."

# Setup VNC configuration
bash /home/gamer/configs/vnc-setup.sh

# Kill any existing VNC servers
vncserver -kill :0 2>/dev/null || true
vncserver -kill :1 2>/dev/null || true

# Start TigerVNC server on display :0 (port 5900)
echo "Starting TigerVNC server on display :0..."
vncserver :0 -geometry 1920x1080 -depth 24 -dpi 96

# Wait for VNC to start
sleep 3

# Start noVNC web interface
echo "Starting noVNC web interface..."
websockify --web=/usr/share/novnc/ 6080 localhost:5900 &

# Set display environment
export DISPLAY=:0

# Wait for display server to initialize
echo "Waiting for display server to initialize..."
sleep 10

# Configure display and resolution support
echo "Setting up display configuration..."
bash /home/gamer/configs/display-setup.sh

# Now start user D-Bus with VNC display available
start_user_dbus

# Start Fcitx5 for the VNC session
echo "Starting Fcitx5 for VNC session..."
DISPLAY=:0 fcitx5 -d --replace 2>/dev/null || echo "Warning: Fcitx5 failed to start for VNC"

# Configure gaming environment with error handling
echo "Configuring gaming environment..."
source /home/gamer/configs/lutris-gaming-env.sh || echo "Warning: Gaming environment setup failed, continuing..."

# Wine gaming configuration is handled in wine-dxvk-setup.sh during Wine initialization

# Setup Proton if not already configured (run in background)
setup_proton() {
    if [ ! -d "$HOME/.local/share/lutris/runners/wine/proton-ge" ]; then
        echo "Setting up Proton for better gaming compatibility..."
        bash /home/gamer/configs/proton-setup.sh || echo "Warning: Proton setup failed, continuing..."
    fi
}

setup_proton &

# Configure desktop session for VNC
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

# Lutris shortcut (VNC version with VirtualGL and gaming environment)
cat > $HOME/Desktop/Lutris.desktop << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Lutris 遊戲平台 (GPU加速)
Name[zh_TW]=Lutris 遊戲平台 (GPU加速)
Name[zh_CN]=Lutris 游戏平台 (GPU加速)
Comment=Gaming Platform with GPU Acceleration
Comment[zh_TW]=具有GPU加速的遊戲平台
Comment[zh_CN]=具有GPU加速的游戏平台
Exec=bash -c 'export DISPLAY=:0 && source /home/gamer/configs/lutris-gaming-env.sh && source $HOME/.gaming-env 2>/dev/null || true && /usr/games/lutris'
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

# Set up audio (PulseAudio) - skip for VNC environment to avoid permission errors
# Audio will be handled by individual applications when needed
echo "Skipping PulseAudio startup in VNC environment to avoid permission conflicts"

echo "Lutris Gaming Desktop started successfully!"
echo "Connect via VNC to:"
echo "  VNC Client: localhost:5900"
echo "  Web Browser: http://localhost:6080"
echo "Username: $USER"
echo "Password: $VNC_PASSWORD (default: gamer)"

# Keep the container running with improved monitoring
echo "Container monitoring started..."

monitor_services() {
    local vnc_restart_count=0
    local last_restart_time=0
    local restart_cooldown=300  # 5 minutes cooldown between restarts
    
    while true; do
        current_time=$(date +%s)
        
        # Enhanced VNC monitoring with multiple checks and cooldown
        vnc_process_ok=$(pgrep -f "Xvnc.*:0" > /dev/null && echo "1" || echo "0")
        vnc_port_ok=$(netstat -ln 2>/dev/null | grep -q ":5900.*LISTEN" && echo "1" || echo "0")
        vnc_connect_ok=$(timeout 3 nc -z localhost 5900 2>/dev/null && echo "1" || echo "0")
        
        # Only restart VNC if ALL checks fail AND we're past the cooldown period
        if [ "$vnc_process_ok" = "0" ] && [ "$vnc_port_ok" = "0" ] && [ "$vnc_connect_ok" = "0" ]; then
            # Check cooldown period to prevent rapid restarts during heavy GPU usage
            time_since_last_restart=$((current_time - last_restart_time))
            if [ $time_since_last_restart -gt $restart_cooldown ]; then
                echo "$(date): VNC server not responding after multiple checks, restarting (attempt $((vnc_restart_count + 1)))..."
                
                # Clean up stale files and processes
                vncserver -kill :0 2>/dev/null || true
                pkill -f "Xvnc.*:0" 2>/dev/null || true
                rm -f /tmp/.X0-lock /tmp/.X11-unix/X0 2>/dev/null || true
                sleep 3
                
                # Start TigerVNC server
                if vncserver :0 -geometry 1920x1080 -depth 24 -dpi 96 2>/dev/null; then
                    echo "$(date): VNC server restarted successfully"
                    vnc_restart_count=$((vnc_restart_count + 1))
                    last_restart_time=$current_time
                    sleep 10  # Give it more time to fully start
                else
                    echo "$(date): Warning: Failed to restart VNC server"
                fi
            else
                # Skip restart due to cooldown - likely GPU intensive operation
                remaining_cooldown=$((restart_cooldown - time_since_last_restart))
                echo "$(date): VNC checks failed but in cooldown period (${remaining_cooldown}s remaining)"
            fi
        elif [ "$vnc_process_ok" = "1" ] && [ "$vnc_port_ok" = "1" ] && [ "$vnc_connect_ok" = "0" ]; then
            # VNC process and port are OK but connection test failed - might be under heavy load
            echo "$(date): VNC server under heavy load, skipping restart"
        fi
        
        # Check if noVNC is running (more lenient)
        if ! pgrep -f "websockify.*6080" > /dev/null; then
            if ! timeout 3 nc -z localhost 6080 2>/dev/null; then
                echo "$(date): noVNC not responding, restarting..."
                pkill -f "websockify.*6080" 2>/dev/null || true
                sleep 2
                websockify --web=/usr/share/novnc/ 6080 localhost:5900 >/dev/null 2>&1 &
                if [ $? -eq 0 ]; then
                    echo "$(date): noVNC restarted successfully"
                else
                    echo "$(date): Warning: Failed to restart noVNC"
                fi
            fi
        fi
        
        # Check if dbus is running
        if ! pgrep -x "dbus-daemon" > /dev/null; then
            echo "$(date): D-Bus stopped, restarting..."
            sudo service dbus restart >/dev/null 2>&1 || echo "$(date): Warning: Failed to restart D-Bus"
        fi
        
        # Check if fcitx5 is running (optional, don't spam logs)
        if ! pgrep -x "fcitx5" > /dev/null; then
            DISPLAY=:0 fcitx5 -d --replace >/dev/null 2>&1 || true
        fi
        
        # Longer sleep interval to reduce monitoring overhead during heavy operations
        sleep 60
    done
}

# Handle signals for graceful shutdown
trap 'echo "Received shutdown signal, cleaning up..."; vncserver -kill :0; pkill -f websockify; pkill -f fcitx5; sudo service dbus stop; exit 0' TERM INT

monitor_services