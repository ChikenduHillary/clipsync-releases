#!/usr/bin/env bash
set -e

REPO="ChikenduHillary/clipsync-releases"

# Resolved from the GitHub API rather than hardcoded, because this script is
# fetched fresh by every `curl | bash` — a pinned version here goes stale the
# moment a release ships and sends everyone to a 404.
#
# Captured into a variable first rather than piped straight into grep -m1:
# grep -m1 exits the instant it finds its match, closing the read end of the
# pipe while curl is still streaming the rest of the (multi-KB) API response
# — curl then dies with "(23) Failure writing output to destination" from
# the broken pipe. Harmless (the version still comes through fine, since
# grep already grabbed its match before the pipe broke), but alarming output
# for something that isn't actually a failure.
API_RESPONSE="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest")"
VERSION="$(echo "$API_RESPONSE" | grep -m1 '"tag_name"' | cut -d'"' -f4 | sed 's/^v//')"

if [ -z "$VERSION" ]; then
    echo "Couldn't determine the latest ClipSync version (GitHub API unreachable or rate-limited)."
    echo "Download manually from: https://github.com/$REPO/releases/latest"
    exit 1
fi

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
