#!/bin/sh
set -eu

version=2.3.1
arch=$(uname -m)
case "$arch" in
    aarch64) checksum=7b0a97492b147a244efc694af25363ef7605575e8cf3f2105858b5da451331b4 ;;
    x86_64) checksum=939a92b5fc83a8ca32a1dc658e17959c5d087f437da40de2b70f59cb015a67bc ;;
    *) echo "Unsupported Selkies architecture: $arch" >&2; exit 1 ;;
esac

package=$(mktemp --suffix=.rpm)
trap 'rm -f "$package"' EXIT
curl -fSL --retry 3 "https://github.com/selkies-project/selkies/releases/download/$version/selkies-$version-$arch.rpm" -o "$package"
echo "$checksum  $package" | sha256sum -c -
sudo dnf install -y --setopt=install_weak_deps=False \
    "$package" ptyxis dejavu-sans-mono-fonts mesa-dri-drivers mesa-libEGL libglvnd-gles

# Ptyxis uses systemd user scopes for its shells. Keep the Selkies display
# while connecting Ptyxis to the guest user's systemd bus.
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications"
cat > "$HOME/.local/bin/ptyxis-selkies" <<'LAUNCHER'
#!/bin/sh
set -eu

if [ -n "${WAYLAND_DISPLAY:-}" ]; then
    case "$WAYLAND_DISPLAY" in
        /*) ;;
        *) export WAYLAND_DISPLAY="$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ;;
    esac
fi
export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
exec /usr/bin/ptyxis "$@"
LAUNCHER
chmod 700 "$HOME/.local/bin/ptyxis-selkies"

sed -e "s|^Exec=ptyxis|Exec=$HOME/.local/bin/ptyxis-selkies|" \
    -e 's/^DBusActivatable=true/DBusActivatable=false/' \
    /usr/share/applications/org.gnome.Ptyxis.desktop \
    > "$HOME/.local/share/applications/org.gnome.Ptyxis.desktop"
