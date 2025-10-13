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

echo "Activating feature 'mise'"

# See: https://github.com/jdx/mise/releases
OS="linux"
ARCH="x64"
MISE_RELEASE_FILENAME="mise-v${VERSION}-${OS}-${ARCH}"

curl -L --fail --remote-name-all "https://github.com/jdx/mise/releases/download/v${VERSION}/${MISE_RELEASE_FILENAME}"
curl -L --fail --remote-name-all "https://github.com/jdx/mise/releases/download/v${VERSION}/SHASUMS256.txt"
sha256sum ${MISE_RELEASE_FILENAME} | sha256sum --check

# Install binary
mv "${MISE_RELEASE_FILENAME}" /usr/local/bin/mise
chmod +x /usr/local/bin/mise
rm SHASUMS256.txt
