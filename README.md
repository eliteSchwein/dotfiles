# SCHW31N Dotfiles

this uses [Rillway](https://github.com/eliteSchwein/rillway) as desktop shell, the images are made ingame or with ai.

> [!IMPORTANT]  
> It is highly recommended that you run the install script in a blank tty session without a WM or Desktop open!

## how to install:

```shell
cd $HOME
git clone https://github.com/eliteSchwein/dotfiles
cd dotfiles
bash install.sh
```

## how to update:

```shell
bash ~/dotfiles/update_dotfiles.sh
```

This pulls the dotfiles, updates the system and installs everything new. It leaves out the steps that are only for a new system: enrolling fingerprints, GPU drivers, Oh My Zsh and building paru. If one of them changed, run its script in `scripts` yourself.

Your own changes in `.config/hypr/hyprland.lua` are kept; changes of `hyprland.lua.dist` are merged into it.

Rillway steps:

- the defaults are in `.config/rillway/deploy.cfg`; what you change in the settings (`SUPER + I`) is saved in `~/.config/rillway/user.cfg` and takes precedence
- pick another wallpaper with `SUPER + W`
- set up your monitors in the settings (`SUPER + I`, page `Monitors`). Rillway saves them in `~/.config/hypr/rillway/monitors.lua`, which stays on this computer and takes precedence over `~/.config/hypr/dms/outputs.lua`

## Login screen

[ReGreet](https://github.com/rharish101/ReGreet) on greetd, in its own Hyprland session. Its files are in `no-stow-root/etc/greetd`:

- `regreet.css` is the look, `regreet.toml` the other settings
- the background follows the lock screen of Rillway: `background.jpg` is the grid, and `lights-*.png`, `wave.png` and `cells.png` move over it. For another background, replace the JPEG and remove the other images from `regreet.css`
- `hyprland.lua` is the Hyprland config of the login screen

They are copies, because the login screen cannot read your home directory. Run `bash scripts/root_link.sh` after changes to the look, and `bash scripts/install_greetd.sh` after changes to `hyprland.lua` or to your monitors. `GREETER_MONITOR=DP-1 bash scripts/install_greetd.sh` chooses the monitor for the login.

To see it in a window: `regreet --demo --logs /tmp/regreet.log --config no-stow-root/etc/greetd/regreet.toml --style no-stow-root/etc/greetd/regreet.css` (the background appears once it is installed).

If it does not start, log in on another TTY (`CTRL + ALT + F3`) and restore the previous config with `sudo cp /etc/greetd/config.toml.bak /etc/greetd/config.toml`, then reboot. The old greeter stays installed until you run the script again after a successful login.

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
| SUPER + SHIFT + C           | Open Clipboard History                     |
| SUPER + E                   | Open File Manager (thunar)                 |
| SUPER + V                   | Toggle Window Floating                     |
| SUPER + P                   | Pin Floating Window                        |
| SUPER + J                   | Switch Split (from horizontal to vertical) |
| SUPER + F                   | Toggle Fullscreen                          |
| SUPER + SHIFT + P or Print  | Take a screenshot                          |
| SUPER + SHIFT + S           | Open Color Picker                          |
| SUPER + W                   | Open Wallpaper Chooser                     |
| SUPER + G                   | Open Game Center                           |
| SUPER + SHIFT + W           | Random Wallpaper                           |
| SUPER + R                   | Open App Launcher                          |
| SUPER + N                   | Open Notifications                         |
| SUPER + SHIFT + N           | Toggle Do Not Disturb                      |
| SUPER + A or Power Key      | Open Control Center                        |
| SUPER + Tab                 | Open Virtual Desktop Overview              |
| SUPER + I                   | Open Rillway Settings                      |
| SUPER + S                   | Open System Monitor                        |
| SUPER + D                   | Open Calendar                              |
| SUPER + SHIFT + M           | Open Radio (Media Player)                  |
| SUPER + U                   | Open Updates and Mic/Camera/Screen Usage   |
| SUPER + T                   | Open Hidden Tray Icons                     |
| SUPER + SHIFT + F           | Show or Hide all Bars                      |
| SUPER + Arrow               | Change Focus of Window                     |
| SUPER + F12                 | Restart Rillway                            |
| SUPER + Right Mouse Key     | Resize Window                              |
| SUPER + Left Mouse Key      | Move Window                                |
| SUPER + .                   | Opens Emote Menu                           |
| SUPER + L                   | Lockscreen                                 |
| Media Keys                  | Control the Player shown in the Bar        |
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
returns to its previous state when you finish or cancel. If that state cannot
be read, privacy turns on.

For gameplay, share the game window rather than the whole monitor: hidden
windows can appear as black rectangles over the game, and desktop layers such
as panels and notifications are not covered by this window rule. Check the
preview in your sharing app before going live.
