# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Docker-based gaming desktop environment featuring Ubuntu 24.04 with Chinese language support, optimized for Taiwan users. The project creates a containerized Xfce desktop with Lutris gaming platform, accessible via VNC with web interface support.

## Architecture

### Multi-stage Docker Build
The Dockerfile uses 5 stages for optimized builds:
1. **base**: Ubuntu 24.04 with Taiwan NCHC mirror configuration and locales
2. **desktop**: Xfce desktop environment, VNC server, Chinese fonts and input methods
3. **graphics**: GPU drivers and graphics utilities (NVIDIA/AMD support)
4. **gaming**: Wine, Lutris, Flatpak installation
5. **final**: User setup, configuration files, and startup scripts

### Key Components
- **Taiwan Mirror Optimization**: Uses `free.nchc.org.tw` for faster package downloads in Taiwan
- **Chinese Language Support**: Full Traditional/Simplified Chinese with Fcitx5 + Chewing/Pinyin input
- **GPU Acceleration**: NVIDIA (primary) and AMD GPU support with proper device passthrough
- **Container Persistence**: Named volumes for user data, games, and configuration

## Essential Commands

### Build and Run
```bash
# Build and start the container
docker-compose up -d

# Build specific stages for debugging
docker build --target desktop -t lutris-desktop:desktop .
docker build --target gaming -t lutris-desktop:gaming .

# Build final image
docker build -t lutris-gaming-desktop:latest .
```

### Container Management
```bash
# Access container shell
docker exec -it lutris-gaming-desktop bash

# Check container status
docker-compose ps

# View logs
docker-compose logs -f

# Stop and remove
docker-compose down
```

### Service Management (inside container)
```bash
# Restart core services
# Restart VNC services
vncserver -kill :1
vncserver :1 -geometry 1920x1080
sudo service dbus restart
fcitx5 -d --replace

# Check service status
# Check VNC status
pgrep -f "Xvnc.*:1"
pgrep -f "websockify.*6080"
pgrep -x "fcitx5"
```

### GPU Debugging
```bash
# Test NVIDIA GPU access
docker exec -it lutris-gaming-desktop nvidia-smi

# Test OpenGL
docker exec -it lutris-gaming-desktop glxinfo | grep "OpenGL"

# Test Vulkan
docker exec -it lutris-gaming-desktop vulkaninfo
```

## Configuration Structure

### Directory Layout
- `configs/`: Configuration files and setup scripts
  - `fontconfig/fonts.conf`: Chinese font rendering configuration
  - `fcitx5-setup.sh`: Chinese input method setup
  - `setup-mirror.sh`: Taiwan NCHC mirror configuration
  - `xfce4/`: Desktop environment settings
- `scripts/startup.sh`: Main container startup script with service initialization

### Environment Variables
Key variables configurable via `.env`:
- `USER/PASSWORD`: Container user credentials (default: gamer/gamer)
- `LANG/LANGUAGE/LC_ALL`: Chinese locale settings (default: zh_TW.UTF-8)
- `TZ`: Timezone (default: Asia/Taipei)
- `NVIDIA_*`: GPU configuration variables

### Volume Mounts
Persistent data stored in named volumes:
- `lutris_home`: User home directory
- `lutris_games`: Game installations
- `lutris_config`: Application configurations
- `wine_data`: Windows compatibility layer data
- `flatpak_data`: Flatpak application data

## Development Workflow

When modifying this project:

1. **Configuration Changes**: Edit files in `configs/` and rebuild
2. **Package Updates**: Modify Dockerfile and test specific build stages
3. **Service Changes**: Update `scripts/startup.sh` and test container restart
4. **GPU Support**: Modify docker-compose.yml device mappings
5. **Mirror Changes**: Update `configs/setup-mirror.sh` and NCHC sources

## Connection Details
- **VNC Client**: localhost:5900
- **Web Browser**: http://localhost:6080
- **Credentials**: gamer/gamer (configurable)
- **Chinese Input**: Ctrl+Space to toggle, Fcitx5 with Chewing/Pinyin
- **Desktop**: Xfce4 with Chinese localization

## Taiwan-Specific Optimizations
The project is specifically optimized for Taiwan users with NCHC mirror configuration, Traditional Chinese as default locale, and Asia/Taipei timezone. When working on this codebase, maintain these regional optimizations.