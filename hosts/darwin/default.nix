{inputs, ...}: {
  mkDarwin = {
    system,
    hostname,
    # Folder in hosts/ to use: lets several Macs (each with its own network
    # name) share one hardware config
    host ? hostname,
    username,
    domain,
    userEmail,
    userFullName,
    ...
  }: let
    rootPath = ./../..;

    osConf = rootPath + "/hosts/${host}/default.nix";
    userOsConf = rootPath + "/users/${username}/darwin.nix";
  in
    inputs.darwin.lib.darwinSystem {
      specialArgs = {inherit inputs system hostname username domain rootPath;};
      modules = [
        ## COMMON
        ./common.nix
        {system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;}

        ## OS
        osConf
        (rootPath + "/lib/darwin.nix")
        userOsConf

        inputs.home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          # Move unmanaged files aside instead of aborting activation
          home-manager.backupFileExtension = "hm-backup";
          home-manager.extraSpecialArgs = {inherit inputs rootPath system hostname username domain userEmail userFullName;};
          home-manager.users.${username} = import (rootPath + "/lib/home.nix");
        }
      ];
    };
}
