{pkgs, ...}: {
  # Helix's defaults already use it: no languages.toml entry needed
  home.packages = [pkgs.yaml-language-server];
}
