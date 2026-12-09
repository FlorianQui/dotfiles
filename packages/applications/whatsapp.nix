# nix-darwin module (macOS only): WhatsApp desktop (https://www.whatsapp.com).
# Installed as a Homebrew cask (no App Store sign-in needed); it updates
# itself, and `just switch` upgrades it too.
{...}: {
  imports = [./homebrew.nix];

  homebrew.casks = ["whatsapp"];
}
