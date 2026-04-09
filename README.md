# dotfiles

> My personal Hyprland setup for Arch Linux — pywal-themed, keyboard-driven, minimal.

<!-- Add a screenshot: ![Preview](preview.png) -->

## Requirements

- Arch Linux
- AUR helper: [paru](https://github.com/Morganamilo/paru) or [yay](https://github.com/Jguer/yay)

## Installation

```bash
git clone https://github.com/<your-username>/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh
```

The script will:
1. Detect your AUR helper (paru or yay)
2. Install all required packages
3. Back up your existing `~/.config` with a timestamp
4. Copy all configs, scripts, and wallpapers into place
5. Apply an initial color scheme with pywal

## Structure

```
dotfiles/
├── config/
│   ├── hypr/          # Hyprland compositor, Hyprlock, Hypridle
│   ├── kitty/         # Terminal emulator
│   ├── waybar/        # Status bar (multiple themes)
│   ├── wofi/          # App launcher + wallpaper picker
│   ├── swaync/        # Notification center
│   ├── wal/           # Pywal color scheme templates
│   ├── bottom/        # System monitor (btm)
│   └── starship.toml  # Shell prompt
├── scripts/           # Wallpaper switcher + pywal integration
├── wallpapers/        # Default wallpaper
├── gtk/               # GTK theme settings
├── .zshrc
└── install.sh
```

## Components

| Component | Description | Key packages |
|-----------|-------------|--------------|
| [Hyprland](https://hyprland.org) | Wayland compositor | `hyprland` `hypridle` |
| [Hyprlock](https://github.com/hyprwm/hyprlock) | Screen locker | `hyprlock` |
| [Waybar](https://github.com/Alexays/Waybar) | Status bar | `waybar` |
| [Wofi](https://hg.sr.ht/~scoopta/wofi) | App launcher | `wofi` |
| [Swaync](https://github.com/ErikReider/SwayNotificationCenter) | Notifications | `swaync` |
| [Kitty](https://sw.kovidgoyal.net/kitty/) | Terminal emulator | `kitty` |
| [Starship](https://starship.rs) | Shell prompt | `starship` |
| [Bottom](https://github.com/ClementTsang/bottom) | System monitor | `bottom` |
| [pywal](https://github.com/dylanaraps/pywal) | Dynamic color theming | `python-pywal16` |
| [swww](https://github.com/LGFae/swww) | Wallpaper daemon | `swww` |

## Wallpaper & Theming

Wallpapers and colors are managed dynamically:

1. Open the **wofi wallpaper picker** (bound in hyprland.conf)
2. Select any image from `~/Wallpapers/`
3. **swww** transitions to the new wallpaper
4. **pywal** generates a full color scheme from the image
5. **Waybar**, **Wofi**, **Kitty**, and **Swaync** all update colors automatically

To manually set a wallpaper and regenerate colors:

```bash
wallpaper.sh ~/Wallpapers/your-image.jpg
```

## License

MIT
