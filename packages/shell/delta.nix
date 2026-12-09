{...}: {
  # delta as git's pager. jj reads the same [delta] section from the git
  # config; its pager command is set in jujutsu.nix.
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    enableJujutsuIntegration = false;

    options = {
      navigate = true; # use n and N to move between diff sections
      dark = true;
      line-numbers = false;
      hyperlinks = true;
      # side-by-side = true;
    };
  };
}
