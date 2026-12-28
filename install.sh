#!/usr/bin/env bash

# update system, install apps and dependencies
#
echo "updating system"
sudo pacman -Syu --noconfirm

echo "installing apps & dependencies"
sudo pacman -S --noconfirm \
	base-devel ripgrep fzf go neovim tmux zsh openjdk25-src nvm fontconfig \
	jre8-openjdk-headless jre8-openjdk jdk8-openjdk openjdk8-doc openjdk8-src \
	jdk25-openjdk openjdk25-doc \
    firefox

sudo chsh -s /usr/bin/zsh "$USER"

# install oh-my-zsh
#
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

# set default java versjion
#
echo "set java-25 as default"
sudo archlinux-java set java-25-openjdk

# check if config floder exists
#
if [ ! -d "$HOME/.config" ]; then
	echo "creating .config directory"
	mkdir -p "$HOME/.config"
fi

# create symlink fo configs
# 
echo "creating symlink for configs"

BIN_DIR=$HOME/.local/bin
TMUX_CONFIG=$HOME/.config/tmux
NVIM_CONFIG=$HOME/.config/nvim
ALACRITTY_CONFIG=$HOME/.config/alacritty

if [ ! -d "$BIN_DIR" ]; then
    mkdir -p "$HOME/.local"
    ln -s $HOME/.dotfiles/bin/ "$BIN_DIR"
fi

if [ ! -d "$TMUX_CONFIG" ]; then
    ln -s $HOME/.dotfiles/tmux/ "$TMUX_CONFIG"
fi

if [ ! -d "$NVIM_CONFIG" ]; then
    ln -s $HOME/.dotfiles/nvim/ "$NVIM_CONFIG"
fi

if [ ! -d "$ALACRITTY_CONFIG" ]; then
    ln -s $HOME/.dotfiles/alacritty/ "$ALACRITTY_CONFIG"
fi

# installing source code pro
#
echo "installing fonts"

FONTS_DIR=$HOME/.local/share/fonts

if [ ! -d "$FONTS_DIR" ]; then
	echo "creating fonts directory"
	mkdir -p "$FONTS_DIR"
fi

tar xzf $HOME/.dotfiles/fonts/SourceCodePro.tar.gz -C "$FONTS_DIR"
chmod -R u+w "$FONTS_DIR/SourceCodePro"
fc-cache

# update env
#
echo "updating env"
for rc in "$HOME/.zshrc" "$HOME/.bashrc"; do
	for line in 'export PATH=$HOME/.local/bin/:$PATH' 'source /usr/share/nvm/init-nvm.sh'; do
		# only add lines that are missing, so re-runs don't duplicate them
		grep -qxF "$line" "$rc" 2>/dev/null || echo "$line" >> "$rc"
	done
done

# install latest nodejs LTS version
#
source /usr/share/nvm/init-nvm.sh
nvm install --lts
nvm use --lts
