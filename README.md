# dotfiles

My configs, themed Nord throughout.

Every top-level folder is a [GNU Stow](https://www.gnu.org/software/stow/)
package mirroring `$HOME`, so each one is applied — or left out — on its own.
There is only ever one copy of a config.

```sh
git clone git@github.com:maktowon/dotfiles.git ~/dotfiles
cd ~/dotfiles
stow bat ghostty git hyprland kitty lazygit nvim omp quickshell wezterm yazi zsh
```

| | |
|---|---|
| `zsh` | shell: aliases, history, keybinds, fzf/yazi/lazygit helpers |
| `omp` | oh-my-posh prompt |
| `nvim` | Neovim |
| `kitty` `ghostty` `wezterm` | terminals, same leader and splits in each |
| `yazi` | file manager |
| `lazygit` | git TUI |
| `git` | git itself |
| `bat` | pager and syntax highlighting |
| `hyprland` | Hyprland, split into Lua modules |
| `quickshell` | bar, launcher and lock screen, in QML |
| `getty` | tty1 autologin — a system file, so it has its own `install.sh`; unused on NixOS |
| `nix` | NixOS machine config — see below |

None of this installs the tools. Install them with your package manager;
`nix/modules/home/packages.nix` lists every one and what it is for, which is
worth a read even if you never touch Nix.

## nix

One more config in the pile, for the machines running NixOS. It builds the
whole box — the Hyprland session and every tool the configs above call:

```sh
sudo nixos-rebuild switch --flake ~/dotfiles#pc-nixos
```

It installs programs and nothing else — nothing here is linked into `$HOME`, so
you still run `stow` yourself and a config change never needs a rebuild. GTK
theming, tty1 autologin and fonts are the exceptions, and only because they
have no dotfile to keep.

```
flake.nix                      inputs, one entry per machine
nix/hosts/pc-nixos/            this box: hardware-configuration.nix, bootloader, GPU
nix/modules/nixos/base.nix     nix, locale, network, the user account
nix/modules/nixos/desktop.nix  Hyprland, Pipewire, portals, Thunar, fonts, tty1 autologin
nix/modules/home/packages.nix  every tool the configs call, grouped by stow package
nix/modules/home/gtk.nix       GTK theming
```

To add a machine: copy its generated `hardware-configuration.nix` into
`nix/hosts/<name>/`, give it a `default.nix` like `nix/hosts/pc-nixos/`, and add
a line to `hosts` in `flake.nix`. `desktop.nix` is hardware-neutral, so only the
host file mentions this box's Nvidia card.
