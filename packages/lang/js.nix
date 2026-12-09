{
  pkgs,
  config,
  ...
}: {
  home.packages = with pkgs; [
    nodejs
  ];

  programs.bun.enable = true;

  home.sessionPath = ["${config.home.homeDirectory}/.bun/bin"];
}
