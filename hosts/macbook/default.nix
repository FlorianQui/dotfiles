{rootPath, ...}: {
  imports = [
    (rootPath + "/hosts/macbook/power.nix")
  ];

  security.pam.services = {
    sudo_local.touchIdAuth = true;
    sudo_local.watchIdAuth = true;
    sudo_local.reattach = true; # needed for Touch ID inside zellij
  };
}
