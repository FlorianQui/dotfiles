{
  pkgs,
  lib,
  config,
  username,
  rootPath,
  ...
}: let
  # macOS settings shared by every user; users/<name>/darwin.nix adds the
  # user's own (Dock apps). Every user must import the firefox and alacritty
  # home-manager modules: both packages are read below.
  #
  # Use home-manager's final packages so the app launched from the Dock,
  # Spotlight or Finicky is the configured one (Firefox's wrapper carries its
  # profile folder and policies).
  hm = config.home-manager.users.${username};
  alacritty = hm.programs.alacritty.package;
  firefox = hm.programs.firefox.finalPackage;
in {
  imports = [
    (rootPath + "/packages/applications/homebrew.nix") # for casks not in nixpkgs
    (rootPath + "/packages/applications/finicky.nix") # default browser, routes links (rules in firefox.nix)
    (rootPath + "/packages/applications/qlmarkdown.nix") # Quick Look for Markdown
  ];

  # In /Applications/Nix Apps
  environment.systemPackages = [alacritty firefox];

  # Apps come from /Applications/Nix Apps above: drop home-manager's symlinks
  # in ~/Applications/Home Manager Apps, which only duplicated them. Newer
  # stateVersions (25.11+) copy the apps there instead: turn that off too.
  home-manager.users.${username}.targets.darwin = {
    linkApps.enable = false;
    copyApps.enable = false;
  };

  #### DOCK ####
  system.defaults.dock = {
    autohide = lib.mkDefault true;
    autohide-delay = 0.0; # show the dock as soon as the cursor reaches it
    autohide-time-modifier = 0.15; # short slide instead of the default ~0.5s
    minimize-to-application = true;
    mineffect = "scale";
    launchanim = false;
    show-recents = false;
    expose-group-apps = true; # Mission Control groups windows by app
    # persistent-apps (the Dock's apps) are set per user in users/<name>/darwin.nix
  };

  #### MENU BAR ####
  # Controls added to the menu bar by hand (Screenshot, Calculator) are kept
  # by macOS in an archived blob that can't be declared here: re-add them by
  # hand on a new Mac. Spotlight is hidden in the activation script below.
  system.defaults.controlcenter = {
    BatteryShowPercentage = true;
    Bluetooth = true;
    Display = false;
    AirDrop = false;
    FocusModes = false;
    NowPlaying = false;
    Sound = false;
  };

  #### CLOCK ####
  system.defaults.menuExtraClock = {
    Show24Hour = true;
    ShowDate = 1;
    ShowDayOfMonth = true; # the day number in the date, e.g. "Sun 6 Dec"
    ShowDayOfWeek = true;
    ShowSeconds = false;
  };

  # Hide the input source (keyboard layout) menu
  system.defaults.CustomUserPreferences."com.apple.TextInputMenu".visible = false;

  #### MOUSE ####
  # Swipe between pages (back/forward) with two fingers or the mouse
  system.defaults.NSGlobalDomain.AppleEnableMouseSwipeNavigateWithScrolls = true;
  system.defaults.NSGlobalDomain.AppleEnableSwipeNavigateWithScrolls = true;
  system.defaults.NSGlobalDomain."com.apple.mouse.tapBehavior" = 1; # tap to click
  system.defaults.NSGlobalDomain."com.apple.trackpad.forceClick" = true;
  # Hot corners: bottom left Mission Control, bottom right Quick Note
  system.defaults.dock.wvous-bl-corner = 2;
  system.defaults.dock.wvous-br-corner = 14;
  # Three fingers swipe (spaces, Mission Control) rather than drag: macOS can't
  # do both, and three-finger drag moves the swipes to four fingers.
  system.defaults.trackpad = {
    Clicking = true; # tap to click
    TrackpadThreeFingerDrag = false;
    TrackpadThreeFingerHorizSwipeGesture = 2;
    TrackpadThreeFingerVertSwipeGesture = 2;
  };
  # Clicking in the scroll bar jumps to that spot instead of paging
  system.defaults.NSGlobalDomain.AppleScrollerPagingBehavior = true;

  #### THEME ####
  system.defaults.NSGlobalDomain.AppleInterfaceStyle = "Dark";
  system.defaults.NSGlobalDomain.AppleInterfaceStyleSwitchesAutomatically = false;

  #### FINDER ####
  system.defaults.NSGlobalDomain.AppleShowAllExtensions = true;
  system.defaults.NSGlobalDomain.AppleShowAllFiles = lib.mkDefault true;
  system.defaults.NSGlobalDomain."com.apple.springing.enabled" = true;
  system.defaults.NSGlobalDomain."com.apple.springing.delay" = 1.0;
  system.defaults.finder.FXDefaultSearchScope = "SCcf"; # search the current folder
  # List view everywhere: folders, and search results (a separate setting).
  # A folder whose view was changed by hand keeps it (saved in its .DS_Store).
  system.defaults.finder.FXPreferredViewStyle = "Nlsv";
  system.defaults.CustomUserPreferences."com.apple.finder".FXPreferredSearchViewStyle = "Nlsv";
  system.defaults.finder.NewWindowTarget = "Home";
  system.defaults.finder._FXSortFoldersFirst = true;
  system.defaults.finder._FXSortFoldersFirstOnDesktop = true;
  system.defaults.finder.FXEnableExtensionChangeWarning = false;
  system.defaults.finder.ShowExternalHardDrivesOnDesktop = false;
  system.defaults.finder.ShowRemovableMediaOnDesktop = false;
  system.defaults.finder.QuitMenuItem = true;
  system.defaults.finder.ShowPathbar = true;
  system.defaults.finder.ShowStatusBar = true;
  # Toolbar: macOS's default items without Group and Tags, with Mail and
  # AirDrop added first. This replaces the whole toolbar, so edits made in
  # Customize Toolbar are undone.
  system.defaults.CustomUserPreferences."com.apple.finder"."NSToolbar Configuration Browser" = {
    "TB Display Mode" = 2;
    "TB Icon Size Mode" = 1;
    "TB Is Shown" = 1;
    "TB Size Mode" = 1;
    "TB Item Identifiers" = [
      "com.apple.finder.loc " # Mail.app, see TB Item Plists (trailing space is part of the id)
      "com.apple.finder.AirD"
      "com.apple.finder.BACK"
      "com.apple.finder.SWCH"
      "NSToolbarSpaceItem"
      "com.apple.finder.SHAR"
      "com.apple.finder.ACTN"
      "NSToolbarSpaceItem"
      "com.apple.finder.SRCH"
    ];
    # The app behind each "loc " item, keyed by its position in the list above.
    # A ⌘-dragged app is saved as a file id valid on one Mac only: declare its
    # path instead.
    "TB Item Plists"."0" = {
      _CFURLString = "file:///System/Applications/Mail.app/";
      _CFURLStringType = 15;
    };
  };
  system.defaults.hitoolbox.AppleFnUsageType = "Show Emoji & Symbols";

  #### DEFAULT APPS (+ Spotlight icon) ####
  # What a double-click opens (Space/Quick Look is separate and built in).
  # duti: "<bundle id> <UTI> all" for file types, "<bundle id> <scheme>" for
  # links.
  # http, https and public.html are left alone: macOS sets the three together
  # as the default browser, and changing any of them makes it ask to confirm
  # (set Finicky by hand, see finicky.nix; firefox.nix's rules pass .html
  # files to Firefox).
  # nixpkgs' Firefox is org.nixos.firefox; Mozilla's cask build is
  # org.mozilla.firefox.
  # Activation runs as root, but default apps are per user: run duti as the user.
  system.activationScripts.postActivation.text = let
    defaultApps = pkgs.writeText "default-apps.duti" ''
      org.nixos.firefox public.xhtml all
      org.nixos.firefox public.svg-image all
      org.nixos.firefox public.json all
      org.nixos.firefox mailto
      com.apple.Preview com.adobe.pdf all
      com.apple.Preview public.image all
      com.apple.TextEdit public.plain-text all
      com.apple.TextEdit public.source-code all
      com.apple.TextEdit public.shell-script all
    '';
  in ''
    echo "setting default apps..." >&2
    sudo --user=${username} -- ${lib.getExe pkgs.duti} ${defaultApps} \
      || echo "warning: duti could not apply every default app" >&2

    # Hide the Spotlight menu bar icon (⌘Space still works). This is a
    # per-Mac (ByHost) preference, which system.defaults can't write.
    sudo --user=${username} -- defaults -currentHost write com.apple.Spotlight MenuItemHidden -int 1
  '';

  #### LOGIN ####
  system.defaults.loginwindow.GuestEnabled = false;
  # Keep Restart / Shut Down in the Apple menu. Stated explicitly because
  # nix-darwin doesn't reset a default when its option is removed: an older
  # config set these to true and the values stayed.
  system.defaults.loginwindow.PowerOffDisabledWhileLoggedIn = false;
  system.defaults.loginwindow.RestartDisabledWhileLoggedIn = false;
  system.defaults.loginwindow.ShutDownDisabledWhileLoggedIn = false;

  #### LOCK ####
  # Password required as soon as the screen sleeps or the screensaver starts
  system.defaults.screensaver = {
    askForPassword = true;
    askForPasswordDelay = 0; # seconds
  };

  #### PRIVACY ####
  # Save new documents to disk rather than iCloud by default
  system.defaults.NSGlobalDomain.NSDocumentSaveNewDocumentsToCloud = false;

  #### SCREENSHOT ####
  # mkDefault: users/<name>/darwin.nix may override.
  system.defaults.screencapture.target = lib.mkDefault "clipboard";
  system.defaults.screencapture.type = lib.mkDefault "jpg";

  ####
  system.defaults.NSGlobalDomain.AppleShowScrollBars = "WhenScrolling";
}
