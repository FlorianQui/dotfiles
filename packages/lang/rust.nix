{
  pkgs,
  lib,
  config,
  ...
}: {
  # No toolchain here, not even rustup. Each project's flake provides it,
  # loaded by direnv: rust-overlay reads the project's rust-toolchain.toml, and
  # the devshell's cc does the linking, so rustc, the linker and the
  # measurement tools (cargo-show-asm, cargo-llvm-lines, cargo-bloat,
  # hyperfine) are all pinned by its flake.lock. Outside a project there is no
  # cargo: start a new one from a flake, or `nix shell` a toolchain.
  #
  # Only workflow tooling lives here. These tools run the project's cargo from
  # PATH, so they follow its toolchain.
  home.packages = with pkgs; [
    #### DAILY LOOP ####
    bacon # background check/clippy/test watcher
    cargo-nextest # per-test process isolation, faster than cargo test
    cargo-expand # macro expansion, for the utils-macros crates

    #### DEPENDENCY HYGIENE ####
    cargo-machete # unused dependencies, fast heuristic
    cargo-udeps # unused dependencies, compiler-accurate (needs nightly)

    #### PROFILING ####
    samply # sampling profiler, Firefox Profiler UI (has a flame graph view)
  ];

  # Binaries from `cargo install` (run inside a project)
  home.sessionPath = ["${config.home.homeDirectory}/.cargo/bin"];

  # Helix's Rust highlights plus our own patterns (scopes the blend theme makes
  # bold). A file in ~/.config/helix/runtime replaces the bundled one, so it
  # starts from the bundled one of the Helix in use.
  xdg.configFile."helix/runtime/queries/rust/highlights.scm" = lib.mkIf config.programs.helix.enable {
    source = pkgs.runCommandLocal "helix-rust-highlights.scm" {} ''
      cat ${config.programs.helix.package.runtime}/queries/rust/highlights.scm ${./rust/highlights.scm} > $out
    '';
  };

  # rust-analyzer itself comes from the project's toolchain
  programs.helix.languages = lib.mkIf config.programs.helix.enable {
    language = [
      {
        name = "rust";
        auto-format = true;
      }
    ];

    language-server.rust-analyzer.config = {
      checkOnSave = true;
      diagnostics.disabled = ["inactive-code"];
      check.command = "clippy";
      cargo = {
        features = "all";
        # Build in target/rust-analyzer so clippy-on-save doesn't wait on the
        # target/ lock held by bacon or cargo. Costs disk space.
        targetDir = true;
      };
    };
  };
}
