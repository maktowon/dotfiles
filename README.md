# dotfiles

Linux setup: Hyprland with a Quickshell bar, WezTerm, zsh with oh-my-posh, Neovim. Everything is themed Nord.

## Install on NixOS

`flake.nix` builds the whole machine: the Hyprland session, every tool these
configs call, and the links into `$HOME`. One command on a fresh install:

```sh
git clone git@github.com:maktowon/dotfiles.git ~/dotfiles
sudo nixos-rebuild switch --flake ~/dotfiles#pc-nixos
```

The repo has to sit at `~/dotfiles` — the links point at the working tree, not
at the nix store, so editing a config takes effect right away just like `stow`.
You only rebuild when the *set* of files changes, and because flakes only see
tracked paths, `git add` a new config before rebuilding.

Coming from the stow setup, unlink first or the first switch will move the old
files aside as `*.pre-hm`:

```sh
cd ~/dotfiles && stow -D */
```

### Layout

```
flake.nix                     inputs, and one entry per machine
nix/hosts/pc-nixos/           this box: hardware-configuration.nix + bootloader
nix/modules/nixos/base.nix    nix, locale, network, the user account
nix/modules/nixos/desktop.nix Hyprland, Pipewire, portals, Thunar, fonts, tty1 autologin
nix/modules/home/dotfiles.nix links every package below into $HOME
nix/modules/home/packages.nix every tool the configs call, grouped by package
```

`dotfiles.nix` discovers packages by reading the repo, so a new top-level
folder is picked up with no list to edit.

### Another machine

Copy its generated `hardware-configuration.nix` into `nix/hosts/<name>/`, give
it a `default.nix` like the one in `nix/hosts/pc-nixos/`, and add a line to `hosts`
in `flake.nix`. The system and home modules are shared across all of them.

## Install anywhere else

Each top-level folder is also a plain [GNU Stow](https://www.gnu.org/software/stow/)
package mirroring `$HOME`, so the configs work without Nix — you just install
the tools yourself:

```sh
cd ~/dotfiles
stow hyprland gtk quickshell wezterm zsh omp nvim git   # or any subset
```

`getty` is the exception: it's a system file, not a home one, so it has its own
installer. On NixOS it is unused — `nix/modules/nixos/desktop.nix` sets the same
tty1 autologin natively.

## Packages

| Package | What it is |
|---|---|
| `hyprland` | Hyprland compositor, Lua config split into `modules/` (input, keybinds, monitors, look, …) |
| `quickshell` | Bar, launcher and lock screen |
| `gtk` | Nord GTK theme for Thunar and other GTK apps: [Nordic](https://github.com/EliverLara/Nordic) (GPL-3.0) at `be5bda3`, GTK 3/4 files only. Selected by `hyprland` at startup |
| `wezterm` | Main terminal: sessions, splits, centered status bar, session menu (`sessions.sh`) |
| `kitty`, `ghostty` | Alternative terminals with the same splits and keys, where they support them |
| `zsh` | `.zshrc` (zinit plugins, fzf) and `.zprofile` (starts Hyprland on tty1) |
| `omp` | oh-my-posh prompt |
| `nvim` | Neovim |
| `git` | Git config: SSH for pushes, `gh:` / `me:` URL shortcuts |
| `lazygit`, `yazi`, `bat` | Configs for those tools |
| `getty` | tty1 autologin, for non-NixOS systems |
| `nix` | The flake's modules. Not a stow package |

