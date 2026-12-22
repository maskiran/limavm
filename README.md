# Lima VMs

Create and provision Ubuntu or AlmaLinux VMs using Lima.

## Command-line VMs

```sh
./limavm.sh -n ubuntu-kiran
./limavm.sh -n almalinux-kiran -o almalinux
```

Ubuntu 26.04 LTS and AlmaLinux 10 are the default versions. Use `-v VERSION` to select another available Lima template. Run `./limavm.sh -h` for options.

The launcher installs development packages, configures a UTF-8 locale, creates a Python virtual environment at `~/.venv`, and configures Zsh with Oh My Zsh and the local `kiran` theme. It uses the existing Lima guest user.

## GNOME desktop VMs

Use `-d` to install the distribution's default GNOME desktop and enable remote login over RDP.

```sh
./limavm.sh -n ubuntu-desktop -d
./limavm.sh -n almalinux-desktop -o almalinux -d
```

Desktop provisioning is intended for the default Ubuntu 26.04 and AlmaLinux 10 templates. During setup, you will be prompted to set your Linux guest account password and separate RDP login credentials.

Install Windows App on macOS. The launcher generates an RDP connection file in the VM directory (for example, `~/.lima/ubuntu-desktop/ubuntu-desktop.rdp`). Open it using:

```sh
open -a "Windows App" ~/.lima/ubuntu-desktop/ubuntu-desktop.rdp
```

Authenticate with the RDP credentials, then sign in to GNOME using your Lima guest username and Linux password. The VM uses a locally generated TLS certificate.

The generated file includes `use redirection server name:i:1`, which fixes the Windows App black screen during GNOME Remote Login redirection. If creating a connection manually, export its RDP file, set this property to 1, and import the modified file. Windows App can reuse the imported connection.

To run multiple desktop VMs concurrently, give each a distinct host RDP port:

```sh
RDP_PORT=3390 ./limavm.sh -n almalinux-desktop -o almalinux -d
```

Connect to `localhost:3390` for that VM. RDP uses port 3389 inside each VM and starts automatically when the VM boots.

## Connect or restart

```sh
limactl shell ubuntu-kiran
limactl stop ubuntu-desktop
limactl start ubuntu-desktop
```
