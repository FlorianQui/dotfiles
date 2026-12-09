{rootPath, ...}: {
  # Personal additions to packages/shell/default.nix, which imports this
  imports = [
    #### SHELL ####

    (rootPath + "/packages/shell/nushell.nix") # login shell, started by Alacritty
    (rootPath + "/packages/shell/starship.nix") # prompt
    (rootPath + "/packages/shell/carapace.nix") # completions

    #### TERMINAL ####

    (rootPath + "/packages/shell/zellij.nix") # multiplexer, every window attaches to it
    (rootPath + "/packages/shell/yazi.nix") # file manager, in the zellij layouts

    #### VERSION CONTROL ####

    (rootPath + "/packages/shell/jujutsu.nix") # jj, used instead of git
    (rootPath + "/packages/shell/jjui.nix") # jj TUI, in the zellij layouts
    (rootPath + "/packages/shell/delta.nix") # diff pager for git, jj and jjui
    (rootPath + "/packages/shell/gh.nix") # GitHub CLI, credential helper for HTTPS pushes

    #### AGENTS ####

    (rootPath + "/packages/shell/claude.nix") # Claude Code config

    #### PRESENTATIONS ####

    (rootPath + "/packages/shell/slidev.nix") # slide theme in Helix/Alacritty colors
  ];
}
