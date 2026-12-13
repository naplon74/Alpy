# Alpy

A personal Openbox desktop configuration for **Devuan Linux**.

Alpy is a collection of configs for a lightweight X11 desktop, with a dark look and a simple workflow. It is shared as-is, so feel free to use it as a starting point for your own setup.

## Components

| Component | Purpose |
| --- | --- |
| Openbox | Window manager, keybindings and session startup |
| Polybar | Top panel and system information |
| Rofi | Application launcher |
| Picom | Compositor and transparency |
| Nitrogen | Wallpaper management |
| Kitty | Terminal |
| GTK 2/3/4 | Application appearance |
| Fastfetch | System information |
| Cava | Audio visualizer |

Nemo is used as the file manager.

## Requirements

>[!WARNING]
>Some script are addapted for Devuan which use SysVinit and not systemd. You may need to reconfigure certain command for them to work on Debian.

- Devuan Linux
- Xorg / X11
- Openbox, Polybar, Rofi, Picom and Nitrogen
- Kitty and Thunar
- PulseAudio (`pactl` is used by the Openbox startup script)
- JetBrainsMono and a Nerd Font for the terminal and icons
- Papirus icon theme

Fastfetch and Cava are optional and only needed for their respective configurations. The Openbox theme referenced in `rc.xml` is **[Adwaita-AMOLED](https://github.com/librerob/adwaita-amoled)**.

## Setup

1. Install the applications and fonts listed above.
2. Back up your existing `~/.config` files.
3. Clone the repository:

   ```bash
   git clone https://github.com/naplon74/Alpy.git
   ```

4. Copy the configurations you want into `~/.config`. For example:

   ```bash
   cp -r Alpy/configs/openbox ~/.config/
   cp -r Alpy/configs/rofi ~/.config/
   cp -r Alpy/configs/kitty ~/.config/
   cp -r Alpy/configs/gtk-2.0 ~/.config/
   cp -r Alpy/configs/gtk-3.0 ~/.config/
   cp -r Alpy/configs/gtk-4.0 ~/.config/
   cp -r Alpy/configs/fastfetch ~/.config/
   cp -r Alpy/configs/cava ~/.config/
   ```

   Polybar is configured separately in `/etc/polybar`:

   ```bash
   sudo mkdir -p /etc/polybar
   sudo cp Alpy/configs/polybar/config.ini /etc/polybar/config.ini
   ```

5. Log into an Openbox X11 session. Set your wallpaper with Nitrogen once so `nitrogen --restore` can restore it on later logins.

## Screenshot

![img](assets/screen.png)
![fastfetch](assets/fastfetch.png)

>[!NOTE]
>This is my complete setup with Network & Bluetooth manager as well as oter app. You won't get this result when installing. (Wallpaper not included).

Made with ❤️ by naplon74
