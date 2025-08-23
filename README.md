# Lutris Gaming Desktop Docker

Ubuntu 24.04-based Docker container with Xfce desktop environment, Chinese language support, Taiwan NCHC mirror optimization, Lutris, and VNC support with GPU acceleration and Proton GE integration.

## Features

- **Ubuntu 24.04** base image
- **Taiwan NCHC mirror optimization** (free.nchc.org.tw) for faster downloads
- **Chinese language support** (Traditional/Simplified Chinese)
- **Chinese fonts** (Noto CJK, WenQuanYi, etc.)
- **Chinese input method** (Fcitx5 with Chewing)
- **Xfce** desktop environment
- **VNC** with noVNC web interface for remote desktop access
- **Lutris** gaming platform (system installation)
- **Wine** with gaming optimizations
- **Proton GE** for enhanced game compatibility
- **GPU support** (NVIDIA/AMD) with OpenGL and Vulkan
- **Multi-stage build** for optimized image size

## Prerequisites

### For NVIDIA GPUs:
```bash
# Install nvidia-container-toolkit
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | \
    sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
    sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit
sudo systemctl restart docker
```

## Usage

1. **Clone or create the project directory:**
   ```bash
   mkdir lutris-gaming-desktop
   cd lutris-gaming-desktop
   ```

2. **Build and run:**
   ```bash
   docker-compose up -d
   ```

3. **Connect via VNC:**
   - **VNC Client:** `localhost:5900`
   - **Web Browser:** `http://localhost:6080`
   - **Username:** `gamer`
   - **Password:** `gamer`

4. **Use Chinese Input Method:**
   - Press `Ctrl+Space` to switch between English and Chinese input
   - Access input method settings via desktop shortcut "輸入法設定"
   - Fcitx5 with Chewing (注音) for Traditional Chinese
   - Fcitx5 with Pinyin (拼音) for Simplified Chinese

## Taiwan Mirror Optimization

This container is optimized for Taiwan users with:
- **NCHC Mirror**: Uses `free.nchc.org.tw` for Ubuntu packages
- **Faster Downloads**: Significantly reduced build and runtime package installation time
- **Local CDN**: Flathub uses CDN with good Taiwan coverage
- **Auto-configuration**: Mirrors are automatically configured during startup

## Configuration

### GPU Support

#### NVIDIA (default):
The compose file is pre-configured for NVIDIA GPUs with nvidia-container-toolkit.

#### AMD:
Uncomment the AMD GPU section in `docker-compose.yml`:
```yaml
devices:
  - /dev/dri:/dev/dri
group_add:
  - video
```

### Customization

- **Change credentials:** Modify `USER` and `PASSWORD` in `docker-compose.yml`
- **Resource limits:** Adjust `mem_limit` and `shm_size` based on your system
- **Volumes:** Add shared directories by uncommenting the shared volume mount

## Installed Software

- **Gaming:** 
  - **Lutris:** System installation for optimal performance
  - **Wine:** System-wide installation with gaming optimizations
  - **Proton GE:** Latest community version with DXVK/VKD3D support
- **Desktop:** Xfce4, xfce4-goodies, xfce4-terminal
- **Remote Access:** VNC with noVNC web interface
- **Package Management:** Flatpak with Flathub repository
- **Graphics:** Mesa utils, Vulkan tools, GPU drivers
- **Audio:** PulseAudio support
- **Chinese Support:** 
  - **Fonts:** Noto CJK, WenQuanYi Micro Hei, WenQuanYi Zen Hei, AR PL fonts
  - **Input Method:** Fcitx5 with Chewing (Traditional Chinese), Pinyin (Simplified Chinese)
  - **Language Packs:** Traditional Chinese (zh_TW), Simplified Chinese (zh_CN)

## Volumes

- `lutris_home`: User home directory
- `lutris_games`: Games installation directory
- `lutris_config`: User configuration files
- `wine_data`: Wine prefix data
- `flatpak_data`: Flatpak applications and data

## Ports

- `5900`: VNC (Virtual Network Computing)
- `6080`: noVNC web interface

## Mirror Configuration

### Automatic Mirror Setup
The container automatically configures Taiwan NCHC mirror on startup. If you need to manually reconfigure:

```bash
# Inside the container
docker exec -it lutris-gaming-desktop bash
sudo /home/gamer/configs/setup-mirror.sh
```

### Manual Mirror Configuration
For custom mirror setup, edit the configuration files:
- `/home/gamer/configs/apt-nchc.list` - APT sources list
- `/home/gamer/configs/setup-mirror.sh` - Mirror setup script

## Troubleshooting

### GPU Issues:
```bash
# Check GPU access inside container
docker exec -it lutris-gaming-desktop nvidia-smi  # NVIDIA
docker exec -it lutris-gaming-desktop glxinfo | grep "OpenGL"  # General
```

### VNC Connection Issues:
```bash
# Check VNC server status
docker exec -it lutris-gaming-desktop pgrep -f "Xvnc.*:1"

# Check noVNC web interface
docker exec -it lutris-gaming-desktop pgrep -f "websockify.*6080"

# Restart VNC server
docker exec -it lutris-gaming-desktop vncserver -kill :1
docker exec -it lutris-gaming-desktop vncserver :1 -geometry 1920x1080
```

### Audio Issues:
```bash
# Check audio devices
docker exec -it lutris-gaming-desktop aplay -l
```

## Building from Scratch

```bash
# Build specific stage
docker build --target desktop -t lutris-desktop:desktop .
docker build --target gaming -t lutris-desktop:gaming .

# Build final image
docker build -t lutris-gaming-desktop:latest .
```

## Security Notes

- Container runs with elevated privileges for GPU and audio access
- Default credentials should be changed for production use
- Consider using host networking for better game performance if security allows