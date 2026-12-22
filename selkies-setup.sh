#!/bin/sh
set -eu

umask 077
mkdir -p "$HOME/.config/systemd/user" "$HOME/.config/selkies"

if [ ! -f "$HOME/.config/selkies/selkies.env" ]; then
    cat > "$HOME/.config/selkies/selkies.env" <<EOF
SELKIES_PORT=8080
SELKIES_ENABLE_BASIC_AUTH=false
SELKIES_HTTPS_CERT=$HOME/.local/state/selkies/selkies.pem
SELKIES_HTTPS_KEY=$HOME/.local/state/selkies/selkies.key
EOF
fi

cat > "$HOME/.config/systemd/user/selkies.service" <<'UNIT'
[Unit]
Description=Selkies browser desktop

[Service]
EnvironmentFile=%h/.config/selkies/selkies.env
ExecStart=/usr/bin/selkies
Restart=on-failure
RestartSec=5

[Install]
WantedBy=default.target
UNIT

sudo loginctl enable-linger "$(id -un)"
systemctl --user daemon-reload
systemctl --user enable selkies.service
systemctl --user restart selkies.service
