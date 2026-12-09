{
  lib,
  rootPath,
  username,
  ...
}: let
  userLang = rootPath + "/users/${username}/lang.nix";
in {
  # Language tooling every user gets: the formats this repo is written in.
  # Each module adds LSPs/formatters and its part of Helix's languages.toml.
  # Programming languages come from users/<name>/lang.nix, imported here when
  # it exists. Compilers and toolchains are pinned per project (flake devshell
  # + direnv), not here.
  imports =
    [
      ./nix.nix # nil, alejandra
      ./markdown.nix # marksman, mpls preview
      ./yaml.nix # yaml-language-server
      ./toml.nix # taplo
    ]
    ++ lib.optional (builtins.pathExists userLang) userLang;
}
