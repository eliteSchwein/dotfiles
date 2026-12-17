# SCHW31N Dotfiles

this is based of [Dank Material Shell](https://github.com/AvengeMedia/DankMaterialShell), the images are made ingame or with ai.

> [!IMPORTANT]  
> It is highly recommended that you run the install script in a blank tty session without a WM or Desktop open!

## how to install:

```shell
cd $HOME
git clone https://github.com/eliteSchwein/dotfiles
cd dotfiles
bash install.sh
```

Dank Material Shell steps:

- set wallpaper to $HOME/wallpapers/ (select any image, it should select all)

Firefox steps:

install this: https://addons.mozilla.org/en-US/firefox/addon/pywalfox/

## keybinds
| Key Combo                   | Description                                |
|-----------------------------|--------------------------------------------|
| SUPER + 1-5                 | switch virtual desktop                     |
| SUPER + SHIFT + 1-5         | move window to virtual desktop             |
| SUPER + ALT + Arrow         | Change Window Size                         |
| SUPER + SHIFT + ALT + Arrow | Fast Change Window Size                    |
| SUPER + Q                   | Open Terminal (Kitty)                      |
| SUPER + C                   | Close Window                               |
| SUPER + M                   | Exit                                       |
| SUPER + SHIFT + C           | Open Clipboard                             |
| SUPER + E                   | Open File Manager (thunar)                 |
| SUPER + V                   | Toggle Window Floating                     |
| SUPER + P                   | Pin Floating Window                        |
| SUPER + J                   | Switch Split (from horizontal to vertical) |
| SUPER + F                   | Toggle Fullscreen                          |
| SUPER + SHIFT + P or Print  | Take a screenshot                          |
| SUPER + SHIFT + S           | Open Color Picker                          |
| SUPER + W                   | Open Wallpaper Chooser                     |
| SUPER + Arrow               | Change Focus of Window                     |
| SUPER + F12                 | Hard Reset Hyprland, Plugins and DMS       |
| SUPER + Right Mouse Key     | Resize Window                              |
| SUPER + Left Mouse Key      | Move Window                                |
| SUPER + .                   | Opens Emote Menu                           |
| SUPER + L                   | Lockscreen                                 |
| SUPER + B                   | Toggle Blue Light Filter                   |
| SUPER + SHIFT + B           | Toggle background blur without changing window transparency |
| SUPER + ALT + P             | Toggle screen-share privacy                |

## Screen-share privacy

Hyprland hides windows and their popups in supported screen shares by default,
except Steam game windows with a `steam_app_<id>` class. The Steam client and
other launchers stay hidden. To allow another game, find its class with
`hyprctl clients` and add it as an alternative in the `screenshare-privacy`
rule in `.config/hypr/configs/rules.lua`, then run `hyprctl reload`.

Press `Super + Alt + P` to toggle privacy. Turning it off can expose windows
in an active share. Reloading the config turns privacy back on.

`Super + Shift + P` and `Print` turn privacy off while `hyprscreenshot` runs.
**Active screen shares can show hidden windows during selection.** Privacy
turns back on when you finish or cancel, even if it was off beforehand.

For gameplay, share the game window rather than the whole monitor: hidden
windows can appear as black rectangles over the game, and desktop layers such
as panels and notifications are not covered by this window rule. Check the
preview in your sharing app before going live.
