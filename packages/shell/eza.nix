{
  lib,
  config,
  ...
}: {
  programs.eza = {
    enable = true;
    icons = "always";
    colors = "always";
    # home-manager's integration would alias `ls` too (see below)
    enableNushellIntegration = false;
  };

  # No `ls` alias: nu's own ls returns a table (ls | where size > 1mb), which
  # eza's text output would replace
  programs.nushell.shellAliases = lib.mkIf config.home.shell.enableNushellIntegration {
    ll = "eza -Alg --icons";
    lt = "eza -lgTL2 --icons";
    ltt = "eza -lgTL4 --git-ignore --icons";
  };
}
