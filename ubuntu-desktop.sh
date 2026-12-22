#!/bin/sh
set -eu

sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y \
    ubuntu-desktop-minimal gnome-remote-desktop openssl

# Ubuntu 26.04 GNOME Shell can fail to display the login dialog if the logo fails to load.
sudo sed -i "s/^#logo=.*/logo=''/" /etc/gdm3/greeter.dconf-defaults
sudo /usr/share/gdm/generate-config
