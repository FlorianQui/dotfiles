# nix-darwin module (macOS only): Finicky, a default browser that opens each
# link in the browser its rules pick. This only installs the app; the rules
# (~/.finicky.js) come from the apps they route to, e.g. firefox.nix.
#
# Set Finicky as the default browser by hand once (System Settings > Desktop &
# Dock > Default web browser): macOS asks to confirm that change, so
# lib/darwin.nix's duti doesn't do it.
#
# Sign-ins that use a web sheet (ASWebAuthenticationSession) don't open a
# link: with Finicky as the default browser, macOS shows its own Safari sheet.
#
# Installed only with nixpkgs' Firefox (enabled, package != null), the only
# case where firefox.nix writes rules. Without Firefox, or with Mozilla's cask
# (package = null, the default browser itself), there is nothing to route.
{
  config,
  lib,
  username,
  ...
}: let
  firefox = config.home-manager.users.${username}.programs.firefox;
in {
  imports = [./homebrew.nix];

  homebrew.casks = lib.mkIf (firefox.enable && firefox.package != null) ["finicky"];
}
