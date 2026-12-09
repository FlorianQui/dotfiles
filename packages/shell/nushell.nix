{
  pkgs,
  lib,
  config,
  ...
}: let
  # Alacritty starts nu directly, so nu never inherits the environment a login
  # shell would set up. Rebuild it from what home-manager declares, which works
  # both under nix-darwin and with standalone home-manager on Linux.
  nixPaths =
    ["${config.home.profileDirectory}/bin"]
    ++ lib.optional pkgs.stdenv.hostPlatform.isDarwin "/run/current-system/sw/bin"
    ++ ["/nix/var/nix/profiles/default/bin"];

  # home-manager writes some session variables in shell syntax that extends
  # the inherited value, e.g. TERMINFO_DIRS = "a:$TERMINFO_DIRS${TERMINFO_DIRS:+:}b".
  # nu doesn't expand it and would store that text as is, so split these into
  # the directories before and after the inherited value and rebuild them in
  # extraEnv, like PATH.
  splitExtension = name: value: let
    parts = lib.splitString "\$${name}\${${name}:+:}" (toString value);
    dirs = s: lib.filter (d: d != "") (lib.splitString ":" s);
  in
    if lib.length parts == 2
    then {
      prepend = dirs (lib.elemAt parts 0);
      append = dirs (lib.elemAt parts 1);
    }
    else null;

  extensions =
    lib.filterAttrs (_: v: v != null)
    (lib.mapAttrs splitExtension config.home.sessionVariables);
  plainVariables = removeAttrs config.home.sessionVariables (lib.attrNames extensions);
  shellSyntaxVariables =
    lib.attrNames
    (lib.filterAttrs (_: v: lib.hasInfix "$" (toString v)) plainVariables);

  extendVariable = name: ext: ''
    $env.${name} = (
      $env.${name}? | default "" |
      split row (char esep) |
      where $it != "" |
      prepend ${builtins.toJSON ext.prepend} |
      append ${builtins.toJSON ext.append} |
      uniq |
      str join (char esep)
    )
  '';
in {
  # Any other shell syntax would reach nu as plain text: fail the build instead.
  assertions = [
    {
      assertion = shellSyntaxVariables == [];
      message = "nushell.nix: home.sessionVariables ${lib.concatStringsSep ", " shellSyntaxVariables} use shell syntax, which nu stores as plain text. Rebuild them in programs.nushell.extraEnv.";
    }
  ];

  home.shell.enableNushellIntegration = true;

  home.sessionPath = ["${config.home.homeDirectory}/.local/bin"];

  programs.nushell = {
    enable = true;

    # Session variables and PATH are loaded by hand below (environmentVariables
    # and extraEnv); keep home-manager's own loader off so they aren't loaded twice.
    loadSessionVariables = false;

    settings = {
      show_banner = false;
    };

    environmentVariables =
      plainVariables
      // {
        SHELL = lib.getExe pkgs.nushell;
      };

    extraEnv =
      ''
        $env.PATH = (
          $env.PATH |
          split row (char esep) |
          prepend ${builtins.toJSON nixPaths} |
          append ${builtins.toJSON config.home.sessionPath} |
          uniq
        )
      ''
      + lib.concatStrings (lib.mapAttrsToList extendVariable extensions);
  };

  # Alacritty starts nu directly, not through a login shell (see above)
  programs.alacritty.settings = lib.mkIf config.programs.alacritty.enable {
    terminal.shell.program = lib.getExe config.programs.nushell.package;

    # nu reads XDG_CONFIG_HOME at startup; without it, it looks in
    # ~/Library/Application Support on macOS
    env.XDG_CONFIG_HOME = config.xdg.configHome;
  };

  # New Zellij panes run nu too
  programs.zellij.settings = lib.mkIf config.programs.zellij.enable {
    default_shell = lib.getExe config.programs.nushell.package;
  };
}
