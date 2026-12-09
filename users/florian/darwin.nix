{
  pkgs,
  config,
  username,
  rootPath,
  ...
}: let
  hm = config.home-manager.users.${username};
in {
  # Shared macOS settings are in lib/darwin.nix
  imports = [
    (rootPath + "/packages/applications/vorssaint.nix")
    (rootPath + "/packages/applications/whatsapp.nix")
    (rootPath + "/packages/applications/discord.nix")
  ];

  system.defaults.dock.persistent-apps = [
    {app = "/Applications/Nix Apps/Firefox.app";} # nixpkgs, see lib/darwin.nix
    {app = "${hm.programs.alacritty.package}/Applications/Alacritty.app";}
    {app = "/Applications/WhatsApp.app";} # Homebrew cask, see whatsapp.nix
    {app = "${pkgs.discord}/Applications/Discord.app";}
  ];

  system.defaults.loginwindow.LoginwindowText = "TU REGARDES QUOI";

  #### TYPING ####
  # No autocorrect or smart punctuation: they mangle code and commands
  # (" -> “, -- -> —). The double-space full stop is left on.
  system.defaults.NSGlobalDomain.NSAutomaticSpellingCorrectionEnabled = false;
  system.defaults.NSGlobalDomain.NSAutomaticCapitalizationEnabled = false;
  system.defaults.NSGlobalDomain.NSAutomaticDashSubstitutionEnabled = false;
  system.defaults.NSGlobalDomain.NSAutomaticQuoteSubstitutionEnabled = false;
}
