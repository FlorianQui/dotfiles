{rootPath, ...}: {
  imports = [
    #### APPLICATIONS ####

    (rootPath + "/packages/applications/firefox.nix")
    (rootPath + "/packages/applications/alacritty.nix")
  ];

  # Moved from 24.11 on 2026-12-07. Changes it brought: apps copied to
  # ~/Applications (turned off in lib/darwin.nix), no man-db in the profile,
  # git no longer pointed at Nix's gnupg. Diff the result before changing again.
  home.stateVersion = "27.05";
}
