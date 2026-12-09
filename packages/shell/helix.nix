{pkgs, ...}: {
  home.packages = with pkgs; [
    #### LSP ####
    # Other languages are in packages/lang (nix, markdown, yaml, toml, rust,
    # cpp), which also adds their part of languages.toml.
    bash-language-server #bash
    lldb #debugger
    # nodePackages.vscode-json-languageserver
    # slint-lsp
    # tinymist
  ];

  programs.helix = {
    enable = true;
    defaultEditor = true;

    # Shared by every user. Edited as TOML, loaded as module settings so a user
    # can override single keys from their own modules (lib.mkForce for plain
    # values and lists: lists from several modules are concatenated).
    settings = builtins.fromTOML (builtins.readFile ./helix/config.toml);
    themes.blend = builtins.fromTOML (builtins.readFile ./helix/themes/blend.toml);
  };
}
