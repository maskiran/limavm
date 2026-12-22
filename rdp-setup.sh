#!/bin/sh
set -eu

GRD_USER=gnome-remote-desktop
GRD_ACCOUNT=$(getent passwd "$GRD_USER")
GRD_HOME=$(printf '%s\n' "$GRD_ACCOUNT" | cut -d: -f6)
: "${GRD_HOME:?GNOME Remote Desktop service home is missing}"
CERT_DIR="$GRD_HOME/.local/share/gnome-remote-desktop"

sudo install -d -m 700 -o "$GRD_USER" -g "$(id -gn "$GRD_USER")" "$GRD_HOME"
sudo -u "$GRD_USER" mkdir -p "$CERT_DIR"
sudo chmod 700 "$CERT_DIR"

if ! sudo test -s "$CERT_DIR/tls.key" || ! sudo test -s "$CERT_DIR/tls.crt"; then
    sudo -u "$GRD_USER" openssl req -x509 -newkey rsa:3072 -nodes -days 720 \
        -subj /CN=localhost -addext "subjectAltName=DNS:localhost,IP:127.0.0.1" \
        -keyout "$CERT_DIR/tls.key" -out "$CERT_DIR/tls.crt"
fi

echo "Set the Linux password for $(id -un):"
sudo passwd "$(id -un)"

sudo grdctl --system rdp set-tls-key "$CERT_DIR/tls.key"
sudo grdctl --system rdp set-tls-cert "$CERT_DIR/tls.crt"

echo "Set the RDP login credentials:"
sudo grdctl --system rdp set-credentials
sudo grdctl --system rdp enable

# The Lima user manager may have started before the desktop packages were installed.
systemctl --user daemon-reload
systemctl --user enable --now pipewire.socket wireplumber.service
systemctl --user start pipewire.service

sudo systemctl set-default graphical.target
sudo systemctl enable --now gdm.service
sudo systemctl enable --now gnome-remote-desktop.service

sudo grdctl --system status
