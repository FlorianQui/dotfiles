# nix-darwin module (macOS only): Quick Look preview for Markdown.
# Installed system-wide so the bundle in /Applications/Nix Apps is real and its
# extension can register (once the app has been opened).
{pkgs, ...}: {
  environment.systemPackages = [pkgs.qlmarkdown];
}
