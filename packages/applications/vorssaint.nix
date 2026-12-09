# nix-darwin module (macOS only): menu bar toolkit with keep-awake, system
# monitor and volume mixer (https://github.com/vorssaint/vorssaint-utils).
# Not in nixpkgs: installed as a Homebrew cask.
{
  lib,
  rootPath,
  username,
  ...
}: let
  userSettings = rootPath + "/users/${username}/vorssaint/settings.plist";
in {
  imports = [./homebrew.nix];

  homebrew.casks = ["vorssaint"];

  # Start Vorssaint at login: installing a cask doesn't launch it
  launchd.user.agents.vorssaint.serviceConfig = {
    ProgramArguments = ["/usr/bin/open" "-a" "Vorssaint"];
    RunAtLoad = true;
  };

  # Settings backup, as written by Vorssaint's own backup feature. The app
  # keeps its live settings in the com.vorssaint.utils defaults domain and
  # only reads this file when it is imported from Settings. The link is
  # read-only: to update it, save a new backup straight into
  # users/<user>/vorssaint/settings.plist in the repo. Linked only when the
  # user has one.
  home-manager.users.${username}.xdg.configFile."vorssaint/settings.plist" =
    lib.mkIf (builtins.pathExists userSettings) {source = userSettings;};
}
