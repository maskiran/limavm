#!/bin/sh
set -eu

sudo dnf upgrade -y
sudo dnf install -y \
    python3 python3-pip iproute curl-minimal git sudo tmux zsh \
    vim-enhanced tzdata util-linux-user ca-certificates glibc-langpack-en

sudo localectl set-locale LANG=en_US.UTF-8
