#!/bin/sh
set -eu

sudo dnf group install -y "Server with GUI"
sudo dnf install -y gnome-remote-desktop openssl \
    gnome-extensions-app gnome-shell-extension-dash-to-dock

# Reload the D-Bus policy after the GNOME Remote Desktop service user is created.
sudo busctl call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus ReloadConfig

# Keep the default background logo and enable an always-visible bottom dock.
gsettings set org.gnome.shell enabled-extensions "['background-logo@fedorahosted.org', 'dash-to-dock@micxgx.gmail.com']"
gsettings set org.gnome.shell.extensions.dash-to-dock dock-position BOTTOM
gsettings set org.gnome.shell.extensions.dash-to-dock dock-fixed true
