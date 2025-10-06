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

echo "Activating feature 'tetragon-cli'"

# See: https://tetragon.io/docs/installation/tetra-cli/
OS=linux
ARCH=amd64
curl -L --remote-name-all https://github.com/cilium/tetragon/releases/download/v${VERSION}/tetra-${OS}-${ARCH}.tar.gz{,.sha256sum}
sha256sum --check tetra-${OS}-${ARCH}.tar.gz.sha256sum
tar -C /usr/local/bin -xzvf tetra-${OS}-${ARCH}.tar.gz
rm tetra-${OS}-${ARCH}.tar.gz*
