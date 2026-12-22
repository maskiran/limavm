#!/bin/sh
set -eu

if [ ! -d "$HOME/.oh-my-zsh" ]; then
    installer=$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)
    sh -c "$installer" "" --unattended
fi

python3 -m venv "$HOME/.venv"

cat > "$HOME/.zshrc" <<'EOF'
export LANG=en_US.UTF-8
export PATH="$HOME/.venv/bin:$PATH"
export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="kiran"
DISABLE_UNTRACKED_FILES_DIRTY="true"
plugins=(git)

source "$ZSH/oh-my-zsh.sh"
EOF

mkdir -p "$HOME/.oh-my-zsh/custom/themes"
sudo chsh -s "$(command -v zsh)" "$(id -un)"
