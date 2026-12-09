{pkgs, ...}: {
  home.packages = with pkgs; [
    poppler
  ];

  programs.yazi = {
    enable = true;
    shellWrapperName = "yy"; # keep the pre-26.05 default
  };
}
