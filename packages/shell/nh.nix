{config, ...}: {
  # `nh darwin switch` / `nh home switch`: shows a package diff before activating
  programs.nh = {
    enable = true;
    flake = "${config.home.homeDirectory}/dotfiles";
  };
}
