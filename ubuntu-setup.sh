#!/bin/sh
set -eu

sudo apt-get update
sudo env DEBIAN_FRONTEND=noninteractive apt-get upgrade -y --with-new-pkgs
sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y \
    python3 python3-venv iproute2 curl git sudo tmux zsh \
    locales vim tzdata ca-certificates

sudo locale-gen en_US.UTF-8
sudo update-locale LANG=en_US.UTF-8
