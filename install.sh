#!/usr/bin/env sh
set -eu

# install git
sudo apt update
sudo apt --yes install git

# Clone Repo
git clone https://github.com/andigandhi/dotfiles $HOME/.dotfiles

# Install dependencies using apt
sudo apt --yes install \
  zsh \
  sway waybar swaylock swayidle mako-notifier fuzzel foot \
  zathura zathura-pdf-poppler \
  grim slurp wl-clipboard \
  light brillo wlsunset \
  pipewire pipewire-pulse pavucontrol blueman playerctl \
  network-manager network-manager-gnome \
  udiskie ssh-askpass lsd imagemagick inkscape fonts-dejavu-core \
  btop yazi gvfs

# install Oh My Zsh (required by the LCARS zsh theme used in .zshrc;
# --unattended keeps the existing shell and .zshrc untouched)
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# install zed
curl -f https://zed.dev/install.sh | sh

# install Zen Browser
curl -fsSL https://updates.zen-browser.app/appimage.sh | bash

# install Antonio — the LCARS typeface (SIL Open Font License, via Google Fonts)
mkdir -p $HOME/.local/share/fonts
curl -fL -o "$HOME/.local/share/fonts/Antonio.ttf" \
  "https://github.com/google/fonts/raw/main/ofl/antonio/Antonio%5Bwght%5D.ttf"
fc-cache -f

# link config files
mkdir -p $HOME/.config/
ln -s $HOME/.dotfiles/config/* $HOME/.config/

# local, non-committed zsh environment (HASS_SERVER / HASS_TOKEN):
# edit this file after copying!
[ -e $HOME/.config/zsh/env ] || cp $HOME/.dotfiles/config/zsh/env.sample $HOME/.config/zsh/env

# restore yazi plugins (gvfs mounts) declared in config/yazi/package.toml
ya pkg install || true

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

# Not covered by this script:
# - handy (voice transcription, used by sway binds $mod+u) — standalone
#   binary, install manually.
# - FormaDJR Mono Nerd Font is referenced by foot.ini / waybar style but is
#   NOT redistributed here (commercial license); without it they fall back to
#   the default monospace font.

# TODOs:
# - Ly
