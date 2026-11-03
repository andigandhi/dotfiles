# dotfiles
My dotfiles and system configuration for my Debian Sway setup — now in
**LCARS** (Starfleet computer) look. The color palette, shapes and the spirit
of the theming are based on
[joernweissenborn/lcars](https://github.com/joernweissenborn/lcars).

![Screenshot](.images/screenshot.png)

## LCARS theming

Every visual component is skinned with the classic LCARS palette
(neon-carrot, golden-tanoi, anakiwa, blue-bell, eggplant, hopbush, … on black):

- **wallpaper**: an LCARS main-viewer layout (`.images/wallpaper-lcars.svg`,
  rendered to PNG via `bins/make-wallpaper.sh`)
- **waybar**: segmented endcap bars with elbow-style workspace dock and
  golden-tanoi clock display
- **foot**: LCARS 16-color ANSI scheme on black
- **fuzzel / mako / swaylock / sway borders**: matching palette
- **zsh**: custom LCARS prompt (`config/zsh-custom/themes/lcars.zsh-theme`)
  with endcap bars and a live STARDATE readout
- **zathura / btop**: LCARS color schemes
- **sounds**: original LCARS interface tones from the lcars project —
  `lcars-beep [beep|deny|ready|alert|red]`

## Installation

To install all software and dotfiles on a Debian system just enter the following command:
```
curl -f https://raw.githubusercontent.com/andigandhi/dotfiles/refs/heads/main/install.sh | sh
```

## Software used
- window manager: [sway](https://swaywm.org/)
- statusbar: [waybar](https://github.com/Alexays/Waybar)
- application launcher: [fuzzel](https://codeberg.org/dnkl/fuzzel)
- notification daemon: [mako](https://github.com/emersion/mako)
- lock screen: [swaylock](https://github.com/swaywm/swaylock)

The following are the programs used in this setup:
- terminal: [foot](https://codeberg.org/dnkl/foot)
- browser: [Zen Browser](https://zen-browser.app/)
- document viewer: [zathura](https://pwmt.org/projects/zathura/)
- system monitor: [btop](https://github.com/aristocratos/btop)
- file manager: [yazi](https://github.com/sxyazi/yazi)
- calendar: [khal](https://github.com/pimutils/khal)

## Credits
- Base Configs: [Lokesh Krishna's dotfiles](https://github.com/lokesh-krishna/dotfiles)
- LCARS palette, layout and sounds: [joernweissenborn/lcars](https://github.com/joernweissenborn/lcars)
- LCARS typeface: [Antonio](https://fonts.google.com/specimen/Antonio) (SIL OFL), installed by `install.sh`
- Old Backgound Image: [Dreamypixel](https://dreamypixel.com/kamnik-alps-sunset/)
- Font: [Forma DJR Mono](https://djr.com/forma-mono)
