{username, ...}: {
  # Personal additions to packages/applications/firefox.nix, which imports this
  programs.firefox.profiles.${username} = {
    #### CONTAINERS ####

    containersForce = true;
    containers = {
      Personal = {
        id = 1;
        icon = "fingerprint";
        color = "blue";
      };
    };

    settings = {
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
