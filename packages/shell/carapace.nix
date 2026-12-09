{pkgs, ...}: {
  # Completions for most CLIs come from carapace. For a command it has no
  # completer for, it falls back to fish's completions (fish's own, and those
  # in ~/.config/fish/completions).
  programs.carapace = {
    enable = true;
    environment.CARAPACE_BRIDGES = "fish";
    extraPackages = [pkgs.fish];
  };
}
