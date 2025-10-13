#!/bin/sh
set -e

apt_get_update()
{
    if [ "$(find /var/lib/apt/lists/* | wc -l)" = "0" ]; then
        echo "Running apt-get update..."
        apt-get update -y
    fi
}

# Checks if packages are installed and installs them if not
check_packages() {
    if ! dpkg -s "$@" > /dev/null 2>&1; then
        apt_get_update
        apt-get -y install --no-install-recommends "$@"
    fi
}

export DEBIAN_FRONTEND=noninteractive

check_packages curl ca-certificates

echo "Activating feature 'talosctl'"

# See: https://github.com/siderolabs/talos/releases
OS=linux
ARCH=amd64
curl -L --fail --remote-name-all "https://github.com/siderolabs/talos/releases/download/v${VERSION}/talosctl-${OS}-${ARCH}"
curl -L --fail --remote-name-all "https://github.com/siderolabs/talos/releases/download/v${VERSION}/sha256sum.txt"
sha256sum talosctl-${OS}-${ARCH} | sha256sum --check

# Install binary
install -m 555 talosctl-${OS}-${ARCH} /usr/local/bin/talosctl
rm talosctl-${OS}-${ARCH} sha256sum.txt
