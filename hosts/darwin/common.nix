{
  username,
  rootPath,
  ...
}: {
  imports = [
    (rootPath + "/hosts/common.nix")

    #### PACKAGES ####

    (rootPath + "/hosts/darwin/network.nix")
  ];

  nix = {
    settings.trusted-users = ["root" username];
  };

  system.primaryUser = username;

  users.users.${username} = {
    home = "/Users/${username}";
  };
}
