# UNUSED for now: Firefox comes from nixpkgs and Finicky is the default
# browser (see finicky.nix). Kept to switch back to Mozilla's signed build; to
# do so, also set programs.firefox.package = null on macOS in firefox.nix.
#
# nix-darwin module (macOS only): Mozilla's Firefox, installed as a Homebrew
# cask. Its profile, settings and policies are in the home-manager module
# firefox.nix, which every user imports. Firefox updates itself.
{
  config,
  username,
  ...
}: let
  hm = config.home-manager.users.${username};
in {
  imports = [./homebrew.nix];

  homebrew.casks = ["firefox"];

  # The profile is outside Firefox's own folder (see configPath in
  # firefox.nix). MOZ_APP_DATA points Firefox at it and MOZ_LEGACY_PROFILES
  # makes it use profiles.ini's default profile, as the nixpkgs wrapper did.
  # Apps opened from the Dock or by a link get launchd's environment, not a
  # shell's: set the variables there at login (and on a switch that changes
  # this agent). Firefox started before this runs (e.g. reopened at login)
  # misses its profile: quit and reopen it.
  #
  # The variables reach every app of the session, not only Firefox. Any other
  # Mozilla-based app (Thunderbird, Zen, LibreWolf, Floorp...) would read
  # MOZ_APP_DATA too and open Firefox's profiles.ini: don't install one
  # without scoping this first.
  launchd.user.agents.firefox-env.serviceConfig = {
    ProgramArguments = [
      "/bin/sh"
      "-c"
      ''
        /bin/launchctl setenv MOZ_APP_DATA "${hm.home.homeDirectory}/${hm.programs.firefox.configPath}"
        /bin/launchctl setenv MOZ_LEGACY_PROFILES 1
      ''
    ];
    RunAtLoad = true;
  };
}
