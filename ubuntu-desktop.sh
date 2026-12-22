#!/bin/sh
set -eu

version=2.3.1
arch=$(dpkg --print-architecture)
case "$arch" in
    arm64) checksum=ae1b9d97a7d858c6f09eeb0c680ef1ee5b183a564a3e6b47f542304409028fec ;;
    amd64) checksum=65573350b25c88141990a675d4208a0eabf11582328346b351929600388cca0d ;;
    *) echo "Unsupported Selkies architecture: $arch" >&2; exit 1 ;;
esac

package=$(mktemp --suffix=.deb)
trap 'rm -f "$package"' EXIT
curl -fSL --retry 3 "https://github.com/selkies-project/selkies/releases/download/$version/selkies-$version-$arch.deb" -o "$package"
echo "$checksum  $package" | sha256sum -c -
sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    "$package" ghostty fonts-dejavu-core libgl1-mesa-dri libegl1
