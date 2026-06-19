#!/usr/bin/env bash
set -e

REPO="ChikenduHillary/clipsync-releases"
VERSION="0.1.0"
BASE="https://github.com/$REPO/releases/download/v$VERSION"

echo "Installing ClipSync v$VERSION..."

if [ -f /etc/debian_version ]; then
    FILE="ClipSync_${VERSION}_amd64.deb"
    curl -fsSL "$BASE/$FILE" -o "/tmp/$FILE"
    sudo dpkg -i "/tmp/$FILE"
    rm "/tmp/$FILE"
elif [ -f /etc/fedora-release ] || [ -f /etc/redhat-release ] || [ -f /etc/centos-release ]; then
    FILE="ClipSync-${VERSION}-1.x86_64.rpm"
    curl -fsSL "$BASE/$FILE" -o "/tmp/$FILE"
    sudo rpm -i "/tmp/$FILE"
    rm "/tmp/$FILE"
else
    echo "Unsupported Linux distro."
    echo "Download manually from: https://github.com/$REPO/releases/tag/v$VERSION"
    exit 1
fi

echo "ClipSync installed successfully. Launch it from your app menu or type 'clipsync' in the terminal."
