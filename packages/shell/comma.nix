{inputs, ...}: {
  imports = [
    inputs.nix-index-database.homeModules.nix-index
  ];

  # `, cowsay` runs any nixpkgs binary without installing it,
  # using a prebuilt nix-index database
  programs.nix-index-database.comma.enable = true;
}
