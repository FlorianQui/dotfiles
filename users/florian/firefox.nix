{
  pkgs,
  username,
  ...
}: {
  # Personal additions to packages/applications/firefox.nix, which imports this
  programs.firefox.profiles.${username} = {
    #### CONTAINERS ####

    containersForce = true;
    containers = {};

    #### SEARCH ####

    search = {
      order = ["google" "nixos"];

      engines.nixos = {
        name = "NixOs Packages";
        definedAliases = ["@nixos" "@pkgs"];
        icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
        urls = [
          {
            template = "https://search.nixos.org/packages?";
            params = [
              {
                name = "query";
                value = "{searchTerms}";
              }
            ];
          }
        ];
      };
    };

    #### LINK HANDLERS ####
    # mailto: links (macOS sends them to Firefox, see lib/darwin.nix) open a
    # Gmail draft. This replaces the whole handlers.json: Firefox rewrites it
    # when a choice changes in Settings > Applications, and force puts this
    # one back at the next switch. Add lasting choices here instead.
    handlers = {
      force = true;
      schemes.mailto = {
        action = 2; # use the handler below
        ask = false;
        handlers = [
          {
            name = "Gmail";
            uriTemplate = "https://mail.google.com/mail/?extsrc=mailto&url=%s";
          }
        ];
      };
    };

    settings = {
      #### AICHAT ####

      "browser.ml.chat.provider" = "https://gemini.google.com";

      #### CONTAINERS ####

      # Clicking + (new tab) offers a container menu instead of a long press
      "privacy.userContext.newTabContainerOnLeftClick.enabled" = false;
    };
  };

  # Multi-Account Containers, needed by the containers above
  programs.firefox.policies.ExtensionSettings."@testpilot-containers" = {
    installation_mode = "force_installed";
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/multi-account-containers/latest.xpi";
  };
}
