{
  pkgs,
  lib,
  config,
  rootPath,
  username,
  ...
}: let
  userDir = rootPath + "/users/${username}/zellij";
  userConfig = userDir + "/config.kdl";
  userLayouts = userDir + "/layouts";
in {
  programs.zellij = {
    enable = true;

    # Nix can't parse KDL, so the shared config and the user's additions are
    # joined as text: users/<name>/zellij/config.kdl is appended when it exists.
    extraConfig =
      builtins.readFile ./zellij/config.kdl
      + lib.optionalString (builtins.pathExists userConfig) (
        "\n" + builtins.readFile userConfig
      );
  };

  # Layouts are personal (they name each user's tools): link the user's own
  # layouts folder when it exists.
  xdg.configFile."zellij/layouts" = lib.mkIf (builtins.pathExists userLayouts) {
    source = userLayouts;
    recursive = true;
  };

  # Read by zellij.nu when nu starts outside Zellij: every terminal window
  # reattaches to the same session (created if needed), and quitting or
  # detaching from Zellij closes the window instead of leaving a bare shell.
  # home.sessionVariables = {
  #   ZELLIJ_AUTO_ATTACH = "true";
  #   ZELLIJ_AUTO_EXIT = "true";
  # };

  # mkBefore: start Zellij once nu has loaded the environment (written before
  # every extraConfig) but before the integrations (starship, zoxide, carapace,
  # direnv…), which this outer shell, hidden behind Zellij, doesn't need.
  programs.nushell = lib.mkIf config.home.shell.enableNushellIntegration {
    extraConfig = lib.mkBefore ''
      source ${pkgs.nu_scripts}/share/nu_scripts/custom-completions/zellij/zellij-completions.nu
      source ${rootPath}/packages/shell/zellij/zellij.nu

      start_zellij
    '';
  };
}
