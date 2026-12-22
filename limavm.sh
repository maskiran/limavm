#!/bin/sh
set -eu

NAME=
OS=ubuntu
VERSION=
DESKTOP=false
RDP_PORT="${RDP_PORT:-3389}"

usage() {
    cat <<'EOF'
Usage: ./limavm.sh -n NAME [-o OS] [-v VERSION] [-d]

  -n NAME      VM name (required)
  -o OS        ubuntu (default) or almalinux
  -v VERSION   Ubuntu 26.04 or AlmaLinux 10 by default
  -d           Install GNOME desktop and enable RDP
  -h           Show help

Set RDP_PORT to change the host port (default: 3389).
EOF
}

while getopts "n:o:v:dh" opt; do
    case "$opt" in
        n) NAME="$OPTARG" ;;
        o) OS="$OPTARG" ;;
        v) VERSION="$OPTARG" ;;
        d) DESKTOP=true ;;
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

if [ "$DESKTOP" = true ]; then
    limactl create --name "$NAME" --tty=false --port-forward "$RDP_PORT:3389" "template:$OS-$VERSION"
else
    limactl create --name "$NAME" --tty=false "template:$OS-$VERSION"
fi

limactl start "$NAME"
limactl shell "$NAME" sudo hostnamectl set-hostname "$NAME"

limactl shell --workdir /tmp "$NAME" sh -s < "$SCRIPT_DIR/$OS-setup.sh"
limactl shell --workdir /tmp "$NAME" sh -s < "$SCRIPT_DIR/common-setup.sh"
limactl copy "$SCRIPT_DIR/kiran.zsh-theme" "$NAME:.oh-my-zsh/custom/themes/kiran.zsh-theme"

if [ "$DESKTOP" = true ]; then
    limactl shell --workdir /tmp "$NAME" sh -s < "$SCRIPT_DIR/$OS-desktop.sh"
    limactl copy "$SCRIPT_DIR/rdp-setup.sh" "$NAME:/tmp/rdp-setup.sh"
    limactl shell --tty=true "$NAME" sh /tmp/rdp-setup.sh
    RDP_FILE="${LIMA_HOME:-$HOME/.lima}/$NAME/$NAME.rdp"
    cat > "$RDP_FILE" <<EOF
full address:s:localhost:$RDP_PORT
screen mode id:i:1
use redirection server name:i:1
prompt for credentials:i:1
EOF
    echo "Connect using: open -a \"Windows App\" \"$RDP_FILE\""
else
    echo "Connect with: limactl shell $NAME"
fi
