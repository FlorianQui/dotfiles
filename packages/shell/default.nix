{
  lib,
  rootPath,
  username,
  ...
}: let
  userShell = rootPath + "/users/${username}/shell.nix";
in {
  # Shell tools every user gets. Shell, prompt, multiplexer and personal tools
  # come from users/<name>/shell.nix, imported here when it exists.
  imports =
    [
      #### TOOLS ####

      ./eza.nix # ls replacement (ll, lt, ltt)
      ./bat.nix # cat with syntax highlighting
      ./fd.nix # find replacement
      ./just.nix # command runner for justfile recipes
      ./zoxide.nix # `z` to jump to directories

      #### EDITOR ####

      ./helix.nix # $EDITOR, also used by jj

      #### VERSION CONTROL ####

      ./git.nix

      #### NIX ####

      ./nh.nix # used by `just switch`
      ./direnv.nix # loads each project's devshell
      ./comma.nix # `, cmd` runs any nixpkgs binary
    ]
    ++ lib.optional (builtins.pathExists userShell) userShell;
}
