{
  pkgs,
  lib,
  config,
  ...
}: {
  home.packages = with pkgs; [
    marksman # LSP
    mpls # live preview in the browser
  ];

  programs.helix.languages = lib.mkIf config.programs.helix.enable {
    language = [
      {
        name = "markdown";
        auto-format = true;
        language-servers = ["marksman" "mpls"];
      }
    ];

    language-server.mpls = {
      command = "mpls";
      args = [
        "--no-auto"
        "--theme"
        "dark"
        "--enable-emoji"
        "--enable-footnotes"
        "--enable-wikilinks"
      ];
    };
  };
}
