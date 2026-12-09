{rootPath, ...}: {
  imports = [
    #### APPLICATIONS ####

    (rootPath + "/packages/applications/firefox.nix")
    (rootPath + "/packages/applications/alacritty.nix")
  ];

  # Home first set up with home-manager 27.05: never change it afterwards
  home.stateVersion = "27.05";
}
