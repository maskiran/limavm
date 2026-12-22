#!/bin/sh
set -eu

NAME=
OS=ubuntu
VERSION=
INSTALL_DESKTOP=false
SELKIES_PORT="${SELKIES_PORT:-8080}"

usage() {
    cat <<'EOF'
Usage: ./limavm.sh -n NAME [-o OS] [-v VERSION] [-d]

  -n NAME      VM name (required)
  -o OS        ubuntu (default) or almalinux
  -v VERSION   Ubuntu 26.04 or AlmaLinux 10 by default
  -d           Install Selkies (Ghostty on Ubuntu, Ptyxis on AlmaLinux)
  -h           Show help

Set SELKIES_PORT to change the browser port (default: 8080).
EOF
}

while getopts "n:o:v:dh" opt; do
    case "$opt" in
        n) NAME="$OPTARG" ;;
        o) OS="$OPTARG" ;;
        v) VERSION="$OPTARG" ;;
        d) INSTALL_DESKTOP=true ;;
        h) usage; exit 0 ;;
        *) usage >&2; exit 1 ;;
    esac
done

if [ -z "$NAME" ]; then
    usage >&2
    exit 1
fi

case "$OS" in
    ubuntu)
        VERSION="${VERSION:-26.04}"
        ;;
    almalinux)
        VERSION="${VERSION:-10}"
        ;;
    *) echo "Unsupported distribution: $OS" >&2; exit 1 ;;
esac

SCRIPT_DIR=$(CDPATH= cd "$(dirname "$0")" && pwd)

set -- create --name "$NAME" --tty=false
if [ "$INSTALL_DESKTOP" = true ]; then
    set -- "$@" --port-forward "$SELKIES_PORT:8080"
fi
limactl "$@" "template:$OS-$VERSION"

limactl start "$NAME"
limactl shell "$NAME" sudo hostnamectl set-hostname "$NAME"

limactl shell --workdir /tmp "$NAME" sh -s < "$SCRIPT_DIR/$OS-setup.sh"
limactl shell --workdir /tmp "$NAME" sh -s < "$SCRIPT_DIR/common-setup.sh"
limactl copy "$SCRIPT_DIR/kiran.zsh-theme" "$NAME:.oh-my-zsh/custom/themes/kiran.zsh-theme"

# Install Ghostty's terminal capabilities if available on the host.
if infocmp -x xterm-ghostty >/dev/null 2>&1; then
    infocmp -x xterm-ghostty | limactl shell --workdir /tmp "$NAME" tic -x -
fi

if [ "$INSTALL_DESKTOP" = true ]; then
    limactl shell --workdir /tmp "$NAME" sh -s < "$SCRIPT_DIR/$OS-desktop.sh"
    if [ "$OS" = ubuntu ]; then
        limactl shell --workdir /tmp "$NAME" sh -c 'mkdir -p ~/.config/ghostty'
        limactl copy "$SCRIPT_DIR/ghostty.conf" "$NAME:.config/ghostty/config.ghostty"
    fi
    limactl shell --workdir /tmp "$NAME" sh -s < "$SCRIPT_DIR/selkies-setup.sh"
    echo "Open https://localhost:$SELKIES_PORT (self-signed certificate)"
else
    echo "Connect with: limactl shell $NAME"
fi

limactl edit --tty=false --shell /usr/bin/zsh "$NAME"
