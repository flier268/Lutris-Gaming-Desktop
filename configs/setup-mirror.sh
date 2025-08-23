#!/bin/bash

# Setup script for Taiwan NCHC mirror optimization

echo "Configuring Taiwan NCHC mirrors for optimal download speed..."

# Backup original sources
sudo cp /etc/apt/sources.list.d/ubuntu.sources /etc/apt/sources.list.d/ubuntu.sources.backup 2>/dev/null || true

# Configure APT to use Taiwan NCHC mirror
sudo sed -i 's|http://archive.ubuntu.com/ubuntu/|http://free.nchc.org.tw/ubuntu/|g' /etc/apt/sources.list.d/ubuntu.sources 2>/dev/null || true
sudo sed -i 's|http://security.ubuntu.com/ubuntu/|http://free.nchc.org.tw/ubuntu/|g' /etc/apt/sources.list.d/ubuntu.sources 2>/dev/null || true

# For older Ubuntu versions that use sources.list
if [ -f /etc/apt/sources.list ]; then
    sudo sed -i 's|http://archive.ubuntu.com/ubuntu/|http://free.nchc.org.tw/ubuntu/|g' /etc/apt/sources.list
    sudo sed -i 's|http://security.ubuntu.com/ubuntu/|http://free.nchc.org.tw/ubuntu/|g' /etc/apt/sources.list
fi

# Update package list with new mirror
echo "Updating package lists from Taiwan NCHC mirror..."
sudo apt-get update

echo "Taiwan NCHC mirror configuration completed!"
echo "Using mirror: http://free.nchc.org.tw/ubuntu/"