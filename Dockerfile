# Multi-stage build for Lutris Gaming Desktop
FROM ubuntu:24.04 AS base

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC
ENV USER=gamer
ENV PASSWORD=gamer
ENV DISPLAY=:10

# Configure Taiwan NCHC mirror for faster downloads
RUN sed -i 's|http://archive.ubuntu.com/ubuntu/|http://free.nchc.org.tw/ubuntu/|g' /etc/apt/sources.list.d/ubuntu.sources && \
    sed -i 's|http://security.ubuntu.com/ubuntu/|http://free.nchc.org.tw/ubuntu/|g' /etc/apt/sources.list.d/ubuntu.sources

# Install base system packages
RUN apt-get update && apt-get install -y \
    software-properties-common \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release \
    sudo \
    locales \
    tzdata \
    && rm -rf /var/lib/apt/lists/*

# Set up locale (Chinese and English)
RUN locale-gen en_US.UTF-8 zh_TW.UTF-8 zh_CN.UTF-8
ENV LANG=zh_TW.UTF-8
ENV LANGUAGE=zh_TW:zh:en_US:en
ENV LC_ALL=zh_TW.UTF-8

# Stage 2: Desktop Environment
FROM base AS desktop

# Install Xfce desktop environment, VNC and Chinese support
RUN apt-get update && apt-get install -y \
    xfce4 \
    xfce4-goodies \
    xfce4-terminal \
    wget \
    novnc \
    websockify \
    xvfb \
    dbus-x11 \
    x11-xserver-utils \
    x11-utils \
    xauth \
    autocutsel \
    xclip \
    # Chinese fonts and input method
    fonts-noto-cjk \
    fonts-noto-cjk-extra \
    fonts-wqy-microhei \
    fonts-wqy-zenhei \
    fonts-arphic-ukai \
    fonts-arphic-uming \
    ibus \
    ibus-chewing \
    ibus-pinyin \
    ibus-table \
    fcitx5 \
    fcitx5-chewing \
    fcitx5-chinese-addons \
    fcitx5-frontend-gtk3 \
    fcitx5-frontend-qt5 \
    fcitx5-config-qt \
    language-pack-zh-hant \
    language-pack-zh-hans \
    # Web browsers - install from Mozilla PPA for better container compatibility
    software-properties-common \
    && add-apt-repository -y ppa:mozillateam/ppa \
    && echo 'Package: *\nPin: release o=LP-PPA-mozillateam\nPin-Priority: 1001' | tee /etc/apt/preferences.d/mozilla-firefox \
    && apt-get update && apt-get install -y \
    firefox \
    firefox-locale-zh-hant \
    firefox-locale-zh-hans \
    && rm -rf /var/lib/apt/lists/*

# Install additional Chinese input method tables (optional)
RUN apt-get update && apt-get install -y \
    ibus-table-wubi \
    ibus-table-cangjie \
    ibus-table-quick \
    2>/dev/null || echo "Some Chinese table packages not available, continuing..." \
    && rm -rf /var/lib/apt/lists/*

# Install TigerVNC and VirtualGL for better 3D acceleration support
RUN apt-get update && apt-get install -y tigervnc-standalone-server tigervnc-common \
    && wget -O virtualgl.deb https://github.com/VirtualGL/virtualgl/releases/download/3.1.1/virtualgl_3.1.1_amd64.deb \
    && apt-get install -y ./virtualgl.deb \
    && rm -f virtualgl.deb \
    && rm -rf /var/lib/apt/lists/*

# Configure VNC
RUN mkdir -p /home/gamer/.vnc
RUN echo "xfce4-session" > /etc/skel/.xsession

# Configure display and resolution support
RUN mkdir -p /etc/X11/xorg.conf.d

# Stage 3: Graphics and GPU support
FROM desktop AS graphics

# Install GPU drivers and utilities
RUN apt-get update && apt-get install -y \
    mesa-utils \
    mesa-vulkan-drivers \
    vulkan-tools \
    vainfo \
    vdpauinfo \
    nvidia-driver-535 \
    libnvidia-gl-535 \
    libnvidia-decode-535 \
    libnvidia-encode-535 \
    xserver-xorg-video-nvidia-535 \
    libegl1-mesa-dev \
    libgl1-mesa-dev \
    libglu1-mesa-dev \
    libxrandr2 \
    libxss1 \
    libxcomposite1 \
    libasound2t64 \
    libxtst6 \
    && rm -rf /var/lib/apt/lists/*

# Install VirtualGL latest version for GPU acceleration in VNC
RUN apt-get update && apt-get install -y jq wget && \
    LATEST_VERSION=$(curl -s https://api.github.com/repos/VirtualGL/virtualgl/releases/latest | jq -r '.tag_name') && \
    DOWNLOAD_URL="https://github.com/VirtualGL/virtualgl/releases/download/${LATEST_VERSION}/virtualgl_${LATEST_VERSION}_amd64.deb" && \
    echo "Downloading VirtualGL ${LATEST_VERSION} from ${DOWNLOAD_URL}" && \
    wget -O /tmp/virtualgl.deb "${DOWNLOAD_URL}" && \
    apt-get install -y /tmp/virtualgl.deb && \
    rm /tmp/virtualgl.deb && \
    rm -rf /var/lib/apt/lists/*

# Stage 4: Gaming and Flatpak
FROM graphics AS gaming

# Install Wine and dependencies
RUN dpkg --add-architecture i386 && \
    apt-get update && apt-get install -y \
    wine \
    winetricks \
    cabextract \
    unzip \
    p7zip-full \
    curl \
    wget \
    git \
    && rm -rf /var/lib/apt/lists/*


# Install essential gaming dependencies and system Lutris
RUN apt-get update && apt-get install -y \
    # 32-bit support for games
    libc6-i386 \
    lib32gcc-s1 \
    # Basic Python for scripts
    python3 \
    python3-pip \
    # Process management
    psmisc \
    # System tools
    pciutils \
    # System Lutris (more stable in Docker than Flatpak version)
    lutris \
    && rm -rf /var/lib/apt/lists/*

# Stage 5: Final setup
FROM gaming AS final

# Create user
RUN useradd -m -s /bin/bash $USER && \
    echo "$USER:$PASSWORD" | chpasswd && \
    usermod -aG sudo $USER && \
    usermod -aG audio $USER && \
    usermod -aG video $USER && \
    echo "$USER ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Create necessary directories
RUN mkdir -p /home/$USER/.config/xfce4 && \
    mkdir -p /home/$USER/Games && \
    chown -R $USER:$USER /home/$USER

# Copy configuration files
COPY --chown=$USER:$USER configs/ /home/$USER/configs/
COPY --chown=$USER:$USER configs/xfce4/ /home/$USER/.config/xfce4/
COPY --chown=$USER:$USER scripts/startup.sh /home/$USER/startup.sh

RUN chmod +x /home/$USER/startup.sh
RUN chmod +x /home/$USER/configs/*.sh

# Configure xRDP for the user
RUN echo "xfce4-session" > /home/$USER/.xsession && \
    chown $USER:$USER /home/$USER/.xsession

# Note: System Lutris is already installed in the gaming stage

# Expose VNC ports
EXPOSE 5900 6080

# Set working directory
WORKDIR /home/$USER

# Switch to the gamer user
USER $USER

# Set entrypoint
CMD ["/home/gamer/startup.sh"]