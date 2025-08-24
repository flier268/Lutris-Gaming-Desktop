#!/bin/bash

# VNC Server Setup Script

echo "Setting up VNC server..."

# Create VNC directory
mkdir -p "$HOME/.vnc"

# Set VNC password (default: gamer)
VNC_PASSWORD=${VNC_PASSWORD:-gamer}
echo "$VNC_PASSWORD" | vncpasswd -f > "$HOME/.vnc/passwd"
chmod 600 "$HOME/.vnc/passwd"

# Create VNC xstartup script
cat > "$HOME/.vnc/xstartup" << 'EOF'
#!/bin/bash

# Uncomment the following two lines for normal desktop:
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS

# Set Chinese environment
export LANG=zh_TW.UTF-8
export LANGUAGE=zh_TW:zh:en_US:en
export LC_ALL=zh_TW.UTF-8

# Input method
export GTK_IM_MODULE=fcitx5
export QT_IM_MODULE=fcitx5
export XMODIFIERS=@im=fcitx5
export INPUT_METHOD=fcitx5

# Desktop environment
export DESKTOP_SESSION="xfce"
export XDG_CURRENT_DESKTOP="XFCE"
export XDG_SESSION_DESKTOP="xfce"
export XDG_SESSION_TYPE="x11"

# Start clipboard manager for VNC sync
which autocutsel >/dev/null 2>&1 && {
    autocutsel -fork -selection PRIMARY &
    autocutsel -fork -selection CLIPBOARD &
} || {
    echo "autocutsel not available, using xclip fallback"
    which xclip >/dev/null 2>&1 && xclip -selection clipboard -o | xclip -selection primary -i &
}

# Start desktop environment
exec startxfce4
EOF

chmod +x "$HOME/.vnc/xstartup"

# Create TigerVNC config
cat > "$HOME/.vnc/config" << EOF
# TigerVNC Server Configuration
geometry=1920x1080
depth=24
dpi=96
desktop=Lutris Gaming Desktop
localhost=no
EOF

echo "VNC setup completed"
echo "VNC password set to: $VNC_PASSWORD"