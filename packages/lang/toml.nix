{pkgs, ...}: {
  # taplo: LSP and formatter. Helix's defaults already use it: no
  # languages.toml entry needed
  home.packages = [pkgs.taplo];
}
