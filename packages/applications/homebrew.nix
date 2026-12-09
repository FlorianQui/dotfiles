# nix-darwin module (macOS only): Homebrew, for apps not in nixpkgs. Imported
# for every Mac by lib/darwin.nix, and by each cask's own module (e.g.
# vorssaint.nix) so it still works on its own.
# nix-darwin drives Homebrew but doesn't install it (https://brew.sh). No
# cleanup: removing a cask doesn't uninstall the app, and brew packages
# installed by hand are left alone.
{
  config,
  username,
  ...
}: {
  homebrew = {
    enable = true;
    # Upgrade outdated casks on each switch. The index is only refreshed with
    # autoUpdate: run `brew update` before adding a new cask.
    onActivation.upgrade = true;
  };

  # brew on PATH, for queries and repairs (`brew reinstall --cask ...`).
  # Add casks here in nix, not with `brew install`.
  home-manager.users.${username}.home.sessionPath = ["${config.homebrew.prefix}/bin"];
}
