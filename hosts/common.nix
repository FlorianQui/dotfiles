{
  pkgs,
  system,
  rootPath,
  ...
}: {
  system.stateVersion = 6;

  imports = [
    (rootPath + "/packages/fonts.nix")
  ];

  nix = {
    # Newest Nix release instead of the version nixpkgs defaults to
    package = pkgs.nixVersions.latest;
    settings = {
      experimental-features = "nix-command flakes";
      warn-dirty = false;
      sandbox = true;
    };
    gc = {
      automatic = true;
      options = "--delete-older-than 30d";
    };
    optimise = {
      automatic = true;
    };
  };

  nixpkgs = {
    hostPlatform = system;
    config = {
      allowUnfree = true;
    };
  };

  environment.systemPackages = with pkgs; [
    coreutils
    wget
    unzip
    git
  ];
}
