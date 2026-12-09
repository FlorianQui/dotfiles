# nix-darwin module (macOS only): Discord (https://discord.com), from nixpkgs.
# Installed system-wide so it lands in /Applications/Nix Apps (Spotlight).
# Discord can't update its own app in the Nix store: if it ever refuses to
# start until updated, `just update` (nixpkgs bumps Discord quickly) fixes it.
{pkgs, ...}: {
  environment.systemPackages = [pkgs.discord];
}
