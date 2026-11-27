{ user, ... }:

{
  imports = [
    ./dotfiles.nix
    ./packages.nix
  ];

  home.username = user;
  home.homeDirectory = "/home/${user}";

  # Same note as system.stateVersion: set once, leave alone.
  home.stateVersion = "26.05";

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  programs.home-manager.enable = true;
}
