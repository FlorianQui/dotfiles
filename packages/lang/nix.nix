{
  pkgs,
  lib,
  config,
  ...
}: {
  home.packages = with pkgs; [
    nil # LSP
    alejandra # formatter
  ];

  programs.helix.languages = lib.mkIf config.programs.helix.enable {
    language = [
      {
        name = "nix";
        auto-format = true;
        formatter = {
          command = "alejandra";
          args = ["--quiet"];
        };
      }
    ];
  };
}
