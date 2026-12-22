# Lima VMs

Create and provision Ubuntu or AlmaLinux VMs using Lima.

## Command-line VMs

```sh
./limavm.sh -n ubuntu-kiran
./limavm.sh -n almalinux-kiran -o almalinux
```

Ubuntu 26.04 LTS and AlmaLinux 10 are the default versions. Use `-v VERSION` to select another available Lima template. Run `./limavm.sh -h` for options.

The launcher installs development packages, configures a UTF-8 locale, creates a Python virtual environment at `~/.venv`, and configures Zsh with Oh My Zsh and the local `kiran` theme. It uses the existing Lima guest user.

## Browser desktops

Use `-d` to install [Selkies](https://docs.selkies.io/native) with Ghostty on Ubuntu 26.04 or Ptyxis on AlmaLinux 10. The built-in Selkies desktop starts at boot.

```sh
./limavm.sh -n ubuntu-web -d
SELKIES_PORT=8081 ./limavm.sh -n alma-web -o almalinux -d
```

Open https://localhost:8080 and accept the local self-signed certificate. The desktop opens without a password. Anyone who can reach the forwarded port can control the VM, so keep it on localhost.

For additional desktop VMs, set a different host port when creating each VM, for example `SELKIES_PORT=8081 ./limavm.sh -n ubuntu-web2 -d`.

Ubuntu desktop provisioning copies `ghostty.conf` to `~/.config/ghostty/config.ghostty` in the guest. Edit the repository file to customize future VMs.

### Selkies settings

Inside the VM, edit `~/.config/selkies/selkies.env` to change the service settings, then run:

```sh
systemctl --user restart selkies.service
```

The guest port defaults to 8080. If you change it, update the Lima port forwarding configuration to match.

## Connect or restart

```sh
limactl shell ubuntu-kiran
limactl stop ubuntu-web
limactl start ubuntu-web
```
