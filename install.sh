#!/usr/bin/env bash
set -e

REPO="ChikenduHillary/clipsync-releases"
VERSION="0.1.0"
BASE="https://github.com/$REPO/releases/download/v$VERSION"

echo "Installing ClipSync v$VERSION..."

if [ -f /etc/debian_version ]; then
    FILE="ClipSync_${VERSION}_amd64.deb"
    curl -fsSL "$BASE/$FILE" -o "/tmp/$FILE"
    # `dpkg -i` doesn't resolve dependencies from repos at all — it just
    # fails hard if something's missing (same class of bug as `rpm -i`
    # below). `apt install ./file.deb` installs the local file AND pulls
    # in whatever it depends on.
    sudo apt install -y "/tmp/$FILE"
    rm "/tmp/$FILE"
elif [ -f /etc/fedora-release ] || [ -f /etc/redhat-release ] || [ -f /etc/centos-release ]; then
    FILE="ClipSync-${VERSION}-1.x86_64.rpm"
    curl -fsSL "$BASE/$FILE" -o "/tmp/$FILE"
    # `rpm -i` only checks whether required libraries are already present
    # and fails with "Failed dependencies" if not — it never installs them.
    # `dnf install` resolves and installs missing deps (e.g.
    # libayatana-appindicator3) from Fedora's repos automatically.
    sudo dnf install -y "/tmp/$FILE"
    rm "/tmp/$FILE"
else
    echo "Unsupported Linux distro."
    echo "Download manually from: https://github.com/$REPO/releases/tag/v$VERSION"
    exit 1
fi

echo "ClipSync installed successfully. Launch it from your app menu or type 'clipsync' in the terminal."
