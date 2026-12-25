# darwin-config
Like NixOS Config, but for macos. Contains system-level config for macos hosts. (pulls in my config from the dotfiles repo)

[nix-darwin](https://github.com/nix-darwin/nix-darwin) manages the system level (root) of the Mac. Everything that belongs to the user account comes from the macOS profiles in [dotfiles](https://github.com/LightJack05/dotfiles), which are imported as home-manager modules, so one switch applies both.

## Profiles

| Profile | Contents |
|---|---|
| `macos` | dotfiles `macos` profile: headless dotfiles, apps, Linux-style keyboard (Karabiner + `US Custom` layout), LinearMouse, macOS defaults; stock macOS window manager |
| `macos-desktop` | dotfiles `macos-desktop` profile: `macos` plus AeroSpace, SketchyBar, Raycast and Shottr |

Both share `configuration.nix`: Nix daemon settings and garbage collection, Touch ID for `sudo` (also inside tmux), the application firewall, Karabiner-Elements' driver and daemons, and display sleep.

## Setup
1. Install Nix with the official multi-user installer. With the Determinate Systems installer, set `nix.enable = false` in `configuration.nix`.
2. Clone this repo and run `./apply.sh macos-desktop` (or `macos`). The profile is saved to `STATE.env`, so afterwards `./apply.sh` and `./update.sh` reuse it.
3. Follow the one-time manual steps in the dotfiles README (permissions, input source, Raycast hotkeys).

`./update.sh` updates all inputs, including the dotfiles, and applies the result.

To test dotfiles changes before pushing them, point `DOTFILES` at a local checkout:

```sh
DOTFILES=~/dotfiles ./apply.sh
```
