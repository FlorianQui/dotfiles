{
  rootPath,
  username,
  ...
}: {
  home = {
    username = username;
    homeDirectory = "/Users/${username}";
    # stateVersion: set in users/<name>/home.nix, to the release the user's
    # home was first set up with (evaluation fails if it is missing).
  };

  programs.home-manager.enable = true;

  xdg.enable = true;

  imports = [
    # Every user: shared shell tools, which also import users/<name>/shell.nix
    (rootPath + "/packages/shell")
    # Every user: shared language tooling, which also imports users/<name>/lang.nix
    (rootPath + "/packages/lang")

    (rootPath + "/users/${username}/home.nix")
  ];
}
