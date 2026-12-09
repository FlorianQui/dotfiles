# nix-darwin module (macOS only): Raycast launcher (https://www.raycast.com).
# Installed as a Homebrew cask, so it can update itself.
{...}: {
  imports = [./homebrew.nix];

  homebrew.casks = ["raycast"];

  # Start Raycast at login: installing a cask doesn't launch it
  launchd.user.agents.raycast.serviceConfig = {
    ProgramArguments = ["/usr/bin/open" "-a" "Raycast"];
    RunAtLoad = true;
  };
}
