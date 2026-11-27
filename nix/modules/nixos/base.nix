# Things every machine gets: nix itself, locale, network, the user account.
{ pkgs, user, ... }:

{
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Deduplicate the store on a timer rather than during every build.
  nix.optimise.automatic = true;

  # claude-code and the nerd fonts are unfree.
  nixpkgs.config.allowUnfree = true;

  time.timeZone = "Europe/Warsaw";
  i18n.defaultLocale = "en_US.UTF-8";

  # Configure connections interactively with nmcli / nmtui.
  networking.networkmanager.enable = true;

  users.users.${user} = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
    ];
    shell = pkgs.zsh;
  };

  # Needed for pkgs.zsh to be a valid login shell; .zshrc comes from stow,
  # so this module must not generate one of its own.
  programs.zsh.enable = true;

  # Only what the whole system needs. Everything the dotfiles use lives in
  # nix/modules/home/packages.nix instead.
  environment.systemPackages = with pkgs; [
    git
    neovim
    wget
    curl
  ];
}
