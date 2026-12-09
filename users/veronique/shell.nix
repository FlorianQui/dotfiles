{rootPath, ...}: {
  # Personal additions to packages/shell/default.nix, which imports this
  imports = [
    #### SHELL ####

    (rootPath + "/packages/shell/nushell.nix") # login shell, started by Alacritty
    (rootPath + "/packages/shell/starship.nix") # prompt
    (rootPath + "/packages/shell/carapace.nix") # completions

    #### TERMINAL ####

    (rootPath + "/packages/shell/zellij.nix") # multiplexer, every window attaches to it

    #### VERSION CONTROL ####

    (rootPath + "/packages/shell/jujutsu.nix") # jj, used instead of git
    (rootPath + "/packages/shell/jjui.nix") # jj TUI
    (rootPath + "/packages/shell/delta.nix") # diff pager for git, jj and jjui
  ];
}
