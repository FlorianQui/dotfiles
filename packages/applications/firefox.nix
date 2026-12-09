{
  config,
  pkgs,
  lib,
  rootPath,
  username,
  ...
}: let
  userFirefox = rootPath + "/users/${username}/firefox.nix";
in {
  # Shared by every user. Containers, the AI chat provider and extra search
  # engines are personal: users/<name>/firefox.nix, when it exists, adds them
  # to programs.firefox.profiles.${username}.
  imports = lib.optional (builtins.pathExists userFirefox) userFirefox;

  programs.firefox = {
    enable = true;

    # nixpkgs' build on every platform. On macOS its wrapper isn't signed by
    # Mozilla, so it isn't the default browser: Finicky is, and opens it (see
    # FINICKY below). firefox-darwin.nix (Mozilla's cask) is kept, unused.

    # macOS 27+ lets only Mozilla-signed processes into "Application
    # Support/Firefox", so home-manager can't write the profile there. Keep it
    # in a separate folder. home-manager passes it to nixpkgs' wrapper
    # (appDataDir), which sets MOZ_APP_DATA and MOZ_LEGACY_PROFILES for
    # Firefox's process only.
    configPath = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin "Library/Application Support/org.nixos.firefox";

    profiles.${username} = {
      id = 0;
      name = "${username}";
      isDefault = true;

      #### SEARCH ####

      search = {
        force = true;
        default = "google";
        privateDefault = "google";

        engines = {
          google.metaData.alias = "@google";
          bing.metaData.hidden = true;
          ddg.metaData.hidden = true;
          qwant.metaData.hidden = true;
          wikipedia.metaData.hidden = true;
        };
      };

      #### SETTINGS ####
      # These go to user.js, which Firefox re-applies at every start. Leave out
      # UI state Firefox writes for itself (sidebar.backupState.*).

      settings = {
        "browser.aboutConfig.showWarning" = false;
        # macOS: Finicky is the default browser, Firefox shouldn't ask to be
        "browser.shell.checkDefaultBrowser" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin false;

        #### NEW TAB (about:home) ####
        # Blank: every section is turned off by the FirefoxHome policy

        "browser.newtabpage.activity-stream.showSearch" = false;

        #### TABS ####

        "sidebar.verticalTabs" = true;
        # Firefox Home, blank (see NEW TAB above)
        "browser.startup.homepage" = "about:home";
        # Restore the previous session's tabs at startup
        "browser.startup.page" = 3;

        #### DENSITY ####

        "browser.compactmode.show" = true;
        "browser.uidensity" = 1; # compact

        #### SIDEBAR ####

        "devtools.toolbox.sidebar.width" = 400;

        "sidebar.revamp" = true;

        "sidebar.animation.enabled" = true;
        "sidebar.animation.duration-ms" = 200;
        "sidebar.animation.expand-on-hover.duration-ms" = 400;

        "sidebar.main.tools" = "aichat,history";
        "sidebar.expandOnHover" = true;
        "sidebar.visibility" = "expand-on-hover";

        #### TOOLBAR ####
        # Firefox Sync does not sync the toolbar layout, so it lives here.
        # currentVersion must match the running Firefox: if it is older,
        # Firefox migrates the layout at every start and can add buttons.
        # After a Firefox update, compare with the value in the profile's
        # prefs.js and bump it (and copy any wanted new button).
        # Buttons listed in `seen` but not placed stay hidden.

        "browser.uiCustomization.state" = builtins.toJSON {
          currentVersion = 28;
          newElementCount = 6;
          dirtyAreaCache = [
            "nav-bar"
            "vertical-tabs"
            "PersonalToolbar"
            "TabsToolbar"
            "unified-extensions-area"
          ];
          placements = {
            nav-bar = [
              "sidebar-button"
              "back-button"
              "forward-button"
              "stop-reload-button"
              "alltabs-button"
              "sync-button"
              "open-file-button"
              "urlbar-container"
              "downloads-button"
              "vertical-spacer"
              "unified-extensions-button"
              "logins-button"
              "fxa-toolbar-menu-button"
              "_testpilot-containers-browser-action"
            ];
            vertical-tabs = ["tabbrowser-tabs"];
            PersonalToolbar = ["personal-bookmarks"];
            TabsToolbar = [];
            toolbar-menubar = ["menubar-items"];
            unified-extensions-area = [];
            widget-overflow-fixed-list = [];
          };
          seen = [
            "developer-button"
            "screenshot-button"
            "reset-pbm-toolbar-button"
            "smartwindow-group-tabs-button"
            "ai-window-toggle"
            "_testpilot-containers-browser-action"
          ];
        };
        # Don't put an "Import bookmarks" button back on the bookmarks toolbar
        "browser.bookmarks.addedImportButton" = true;
      };
    };
  };

  #### POLICIES ####
  # Policies are enforced by Firefox itself: updates can't flip them back.

  programs.firefox.policies = {
    DisplayMenuBar = "default-off";
    PictureInPicture = true;

    DisableTelemetry = true;
    DisableFirefoxStudies = true;
    FirefoxHome = {
      SponsoredTopSites = false;
      SponsoredStories = false;
      SponsoredPocket = false;
      # Blank page: no shortcuts (they fill up from history), no recent
      # activity, stories, weather or widgets (also covers future ones)
      TopSites = false;
      Highlights = false;
      Stories = false;
      Pocket = false;
      Weather = false;
      Widgets.Enabled = false;
    };
    FirefoxSuggest = {
      SponsoredSuggestions = false;
      # Don't send what is typed in the address bar to Mozilla
      OnlineEnabled = false;
      ImproveSuggest = false;
    };

    UserMessaging = {
      ExtensionRecommendations = false;
      FeatureRecommendations = false;
      MoreFromMozilla = false;
      WhatsNew = false;
      UrlbarInterventions = false;
      SkipOnboarding = true;
    };

    # Keep the AI chat sidebar (provider set per user), drop the AI features
    # that aren't used
    GenerativeAI = {
      Chatbot = true;
      SmartWindow = false;
      LinkPreviews = false;
      TabGroups = false;
    };

    # Upgrade every site to HTTPS; a site can still be allowed over HTTP
    HttpsOnlyMode = "enabled";
  };

  #### FINICKY ####
  # macOS, nixpkgs' build only: its wrapper isn't signed by Mozilla, so
  # Finicky (packages/applications/finicky.nix, a nix-darwin module that
  # installs the app) is the default browser and opens Firefox. Mozilla's cask
  # (package = null, see firefox-darwin.nix) can be the default browser itself.
  # Finicky reads ~/.finicky.js; it reloads it when the file changes.
  home.file.".finicky.js" = lib.mkIf (pkgs.stdenv.hostPlatform.isDarwin && config.programs.firefox.package != null) {
    text = ''
      // Generated by Nix (packages/applications/firefox.nix): edit it there
      export default {
        // nixpkgs' Firefox, by bundle id (Mozilla's is org.mozilla.firefox)
        defaultBrowser: "org.nixos.firefox",
        options: {
          hideIcon: true,
        },
        handlers: [
          {
            // System Settings and its panes (Internet Accounts...)
            match: (url, { opener }) =>
              opener?.bundleId?.startsWith("com.apple.systempreferences") ||
              opener?.bundleId?.startsWith("com.apple.Internet-Accounts"),
            browser: "Safari",
          },
        ],
      };
    '';
  };

  # xdg.mimeApps only exists on Linux (and does nothing unless enabled)
  xdg.mimeApps = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    enable = true;
    defaultApplications = {
      "application/pdf" = ["firefox.desktop"];
    };
  };
}
