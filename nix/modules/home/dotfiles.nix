# Replaces `stow`: links every top-level package dir of this repo into $HOME.
#
# Links point at the live working tree, not at the nix store, so editing a
# config takes effect immediately — exactly how stow behaved. Only the *set* of
# links is baked into the generation, so you rebuild when you add a file, not
# when you change one.
{ config, lib, ... }:

let
  # Link target: the checkout, which must live here.
  repo = "${config.home.homeDirectory}/dotfiles";

  # Read at eval time to discover what to link. This is the flake source, so
  # only git-tracked paths are visible: `git add` a new config before rebuilding.
  src = ../../..;

  # Top-level dirs that are not stow packages.
  ignored = [
    "getty" # system file, now handled by nix/modules/nixos/desktop.nix
    "nix" # this flake
  ];

  # Dirs shared by several packages. Descend into these instead of linking
  # them, so the `bat` package doesn't end up owning all of ~/.config.
  shared = [ ".config" ".themes" ".local" ".local/share" ".local/bin" ];

  # Deepest paths (relative to $HOME) that `pkgDir` owns outright.
  targetsIn = pkgDir: prefix:
    lib.concatLists (lib.mapAttrsToList
      (name: type:
        let rel = if prefix == "" then name else "${prefix}/${name}";
        in
        if type == "directory" && lib.elem rel shared
        then targetsIn (pkgDir + "/${name}") rel
        else [ rel ])
      (builtins.readDir pkgDir));

  packages = lib.filter (name: !(lib.elem name ignored))
    (lib.attrNames (lib.filterAttrs (_: type: type == "directory") (builtins.readDir src)));

  linksFor = pkg: lib.listToAttrs (map
    (rel: {
      name = rel;
      value.source = config.lib.file.mkOutOfStoreSymlink "${repo}/${pkg}/${rel}";
    })
    (targetsIn (src + "/${pkg}") ""));
in
{
  home.file = lib.mkMerge (map linksFor packages);
}
