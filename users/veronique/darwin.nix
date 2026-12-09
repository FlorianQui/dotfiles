{
  rootPath,
  ...
}: {
  # Shared macOS settings are in lib/darwin.nix; below, Veronique's own.
  # Values are stated explicitly rather than left out: nix-darwin doesn't
  # reset a default when its option is removed.

  imports = [
    (rootPath + "/packages/applications/vorssaint.nix")
    (rootPath + "/packages/applications/whatsapp.nix")
  ];

  # Mac App Store apps, installed through Homebrew's `mas` (App Store ID from
  # the app's apps.apple.com URL). Needs her Apple ID signed in to the App
  # Store first; removing one here doesn't uninstall it.
  # homebrew.masApps = {
  #   Pages = 409201541;
  #   Numbers = 409203825;
  #   Keynote = 409183694;
  #   "Windows App" = 1295203466; # Microsoft's remote desktop client
  # };

  # TODO: Veronique's Dock apps (office suite, VMware Fusion...)
  system.defaults.dock.persistent-apps = [
    {app = "/Applications/Nix Apps/Firefox.app";} # nixpkgs, see lib/darwin.nix
    {app = "/Applications/WhatsApp.app";} # Homebrew cask, see whatsapp.nix
  ];

  # Writing documents, not code: keep macOS's autocorrect and smart punctuation
  system.defaults.NSGlobalDomain.NSAutomaticSpellingCorrectionEnabled = true;
  system.defaults.NSGlobalDomain.NSAutomaticCapitalizationEnabled = true;
  system.defaults.NSGlobalDomain.NSAutomaticDashSubstitutionEnabled = true;
  system.defaults.NSGlobalDomain.NSAutomaticQuoteSubstitutionEnabled = true;

  # Finder hides dotfiles (.DS_Store, .localized...)
  system.defaults.NSGlobalDomain.AppleShowAllFiles = false;

  # Screenshots saved as PNG files on the Desktop (the macOS defaults)
  system.defaults.screencapture.target = "file";
  system.defaults.screencapture.type = "png";
}
