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

echo "Activating feature 'yq'"

# See: https://github.com/mikefarah/yq/releases
OS=linux
ARCH=amd64
curl -L --fail --remote-name-all "https://github.com/opentofu/opentofu/releases/download/v${VERSION}/tofu_${VERSION}_${OS}_${ARCH}.tar.gz"
curl -L --fail --remote-name-all https://github.com/opentofu/opentofu/releases/download/v${VERSION}/tofu_${VERSION}_SHA256SUMS
sha256sum tofu_${VERSION}_${OS}_${ARCH}.tar.gz | sha256sum --check

# Install binary
tar -xzvf tofu_${VERSION}_${OS}_${ARCH}.tar.gz tofu
install -m 555 tofu /usr/local/bin/tofu
rm tofu_${VERSION}_${OS}_${ARCH}.tar.gz tofu_${VERSION}_SHA256SUMS
