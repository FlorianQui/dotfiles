{...}: {
  # Loads per-project devshells (`use flake` in .envrc) when entering a directory
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    config.global.hide_env_diff = true;
  };
}
