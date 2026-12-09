{
  pkgs,
  lib,
  config,
  ...
}: {
  # Editor-facing C++ tooling only, following nixpkgs.
  #
  # Compilers are pinned in each project's flake devshell: a compiler bump
  # silently changes instantiation counts, .text size and benchmark numbers.
  # A project that needs clangd/clang-format to match its compiler pins
  # clang-tools next to it; direnv puts that one first on PATH. This copy is the
  # fallback everywhere else, and a clangd newer than the compiler is the safe
  # direction (an older one misreads newer flags and language features).
  home.packages = with pkgs; [
    #### LSP + FORMAT ####
    clang-tools # clangd, clang-format, clang-tidy, clang-apply-replacements
    neocmakelsp # cmake LSP

    #### BUILD DRIVERS ####
    cmake
    ninja

    #### STATIC ANALYSIS ####
    cppcheck
    include-what-you-use
  ];

  programs.helix.languages = lib.mkIf config.programs.helix.enable {
    language = [
      {
        name = "cpp";
        auto-format = true;
        language-servers = ["clangd"];
      }
      {
        name = "c";
        auto-format = true;
        language-servers = ["clangd"];
      }
      {
        name = "cmake";
        auto-format = true;
        language-servers = ["neocmakelsp"];
      }
    ];

    language-server = {
      # --query-driver is load-bearing on macOS: clangd comes from nixpkgs but
      # the compile_commands.json entries name Apple clang or a nix gcc. Without
      # an explicit allowlist clangd refuses to interrogate those drivers for
      # their system include paths, and every standard header resolves as
      # "file not found". The list must cover every compiler that can appear as
      # `command` in compile_commands.json.
      clangd = {
        command = "clangd";
        args = [
          "-j=4"
          "--background-index"
          "--clang-tidy"
          "--all-scopes-completion"
          "--completion-style=detailed"
          "--header-insertion=iwyu"
          "--pch-storage=memory"
          "--query-driver=/usr/bin/c++,/usr/bin/cc,/usr/bin/clang++,/nix/store/*/bin/*g++,/nix/store/*/bin/*gcc,/nix/store/*/bin/*clang++"
        ];
      };

      neocmakelsp = {
        command = "neocmakelsp";
        args = ["--stdio"];
      };
    };
  };
}
