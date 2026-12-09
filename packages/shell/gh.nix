{...}: {
  # GitHub CLI. Also registers `gh auth git-credential` as git's credential
  # helper for github.com, so HTTPS pushes (git and jj) use the gh login.
  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
    settings.git_protocol = "https";
  };
}
