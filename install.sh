#!/usr/bin/env sh
set -eu

# install git
sudo apt --yes --force-yes install git

# Clone Repo
git clone https://github.com/andigandhi/dotfiles $HOME/.dotfiles

# Install dependencies using apt
sudo apt --yes --force-yes install sway waybar swaylock fuzzel mako-notifier zathura light zathura-pdf-poppler ssh-askpass lsd udiskie imagemagick zsh inkscape fonts-dejavu-core
sudo apt --yes --force-yes pipewire pipewire-pulse pavucontrol blueman

# install zed
curl -f https://zed.dev/install.sh | sh

# install Zen Browser
bash <(curl https://updates.zen-browser.app/appimage.sh)

# install Antonio — the LCARS typeface (SIL Open Font License, via Google Fonts)
mkdir -p $HOME/.local/share/fonts
curl -fL -o "$HOME/.local/share/fonts/Antonio.ttf" \
  "https://github.com/google/fonts/raw/main/ofl/antonio/Antonio%5Bwght%5D.ttf"
fc-cache -f

# link config files
mkdir -p $HOME/.config/
ln -s $HOME/.dotfiles/config/* $HOME/.config/

# install the LCARS zsh theme into Oh My Zsh (custom dir)
mkdir -p $HOME/.oh-my-zsh/custom/themes
ln -sf $HOME/.dotfiles/config/zsh-custom/themes/lcars.zsh-theme \
  $HOME/.oh-my-zsh/custom/themes/lcars.zsh-theme

# render the LCARS wallpaper (run bins/make-wallpaper.sh again after installing
# Antonio if this ran before the font was registered)
$HOME/.dotfiles/bins/make-wallpaper.sh || true

# set zsh as default shell
sudo chsh -s /usr/bin/zsh $USER
# Link zshrc
ln -s $HOME/.dotfiles/.zshrc $HOME/

# TODOs:
# - Ly
#

sway
