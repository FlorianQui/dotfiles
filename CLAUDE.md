# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## General

From now on, don't just agree with my ideas or take my conclusions for granted. I want a real intellectual challenge, not just approval. When I propose an idea, do this:
 - Question my assumptions. What do I consider true without having truly verified it?
 - Adopt a skeptical point of view. What objections could a critical and well-informed person raise?
 - Check my reasoning. Are there any flaws or logical shortcuts I've ignored?
 - Propose other angles. How could the idea be seen, interpreted, or challenged differently?
 - Prioritize accuracy over approval. If my reasoning is shaky or false, correct me clearly and show me why.
   – Be constructive, but rigorous. You're not here to contradict for the sake of it, but to refine my thinking and keep me lucid.

And if you see me falling into bias or unfounded beliefs, tell me frankly. The goal is to refine our conclusions and how we reach them.

## Overview

This is a personal dotfiles repository using Nix flakes and nix-darwin for macOS configuration management.
The repository manages system-level configurations, user environments, and application settings through declarative Nix expressions.

**Important: This repository uses Jujutsu (jj) as the version control system instead of Git.** Use `jj` commands for all version control operations.

## Architecture

The repository follows a modular structure:

- `flake.nix`: Main entry point defining inputs (nixpkgs, nix-darwin, home-manager) and outputs
- `hosts/`: Host-specific configurations, with `darwin/` containing macOS-specific modules
- `users/`: User-specific configurations and home-manager setups
- `packages/`: Modular package configurations organized by category (applications, shell, lang)
- `lib/home.nix`: Home-manager module that imports user-specific configurations

The configuration uses a factory pattern in `hosts/darwin/default.nix` (`mkDarwin` function) to generate darwin systems with specified parameters (hostname, username, domain, etc.).

## Common Commands

All commands are managed through the `justfile` (similar to Makefile but using `just` command runner):

### System Management
- `just switch [hostname]` - Build, show the package diff and activate the nix-darwin configuration via `nh` (default: current hostname)
- `just build [hostname]` - Build nix-darwin configuration without switching
- `just trace [hostname]` - Build with `--show-trace` for debugging evaluation errors

On macOS home-manager runs as a nix-darwin module, so `just switch` also applies the home configuration.

### Home Manager (standalone, Linux only)
- `just switch-home [username]` / `just build-home [username]` - For a planned standalone home-manager setup (e.g. Ubuntu). Requires a `homeConfigurations.<user>` flake output, which does not exist yet.

### Maintenance
- `just update [inputs...]` - Update all flake inputs, or only the given ones

### Development
- `just edit [username]` - Open development environment using Zellij with dotfiles layout

### Installation
- `just install <hostname>` - Install nix-darwin from scratch (first-time setup, see README)

Claude Code is installed by `just switch` itself: `packages/shell/claude.nix` runs the native installer on activation when `~/.local/bin/claude` is missing. The binary then updates itself; Nix manages only its config.

## Configuration Structure

The system uses a hierarchical configuration approach:
1. Common darwin settings in `hosts/darwin/common.nix`
2. Host-specific overrides in `hosts/[hostname]/default.nix`
3. User-specific darwin settings in `users/[username]/darwin.nix`
4. Home-manager configuration via `lib/home.nix` importing modular packages

Applications and tools are configured as separate modules in `packages/` and imported selectively in user configurations.

### Conventions

- **Portability**: modules in `packages/` should stay reusable by a planned standalone home-manager setup on Linux (e.g. Ubuntu). Guard platform-specific options with `pkgs.stdenv.hostPlatform.isDarwin` / `isLinux`, and use `config.home.homeDirectory` / `config.xdg.configHome` instead of hardcoded `/Users/...` paths.
- **Environment**: Alacritty launches nushell directly, so nu never inherits a login-shell environment. Add PATH entries with `home.sessionPath` and variables with `home.sessionVariables`; `packages/shell/nushell.nix` loads both into nu.
- **Nu scripts** live next to the module that loads them (`packages/shell/<tool>/<name>.nu`, e.g. `jujutsu/todo.nu`), wrapped in a `module` with exported commands. The module sources them through `programs.nushell.extraConfig` (`source ${rootPath}/packages/shell/...`), guarded by `lib.mkIf config.home.shell.enableNushellIntegration`. Personal values (folder lists, accounts) stay in `users/<name>/`, not in `packages/`.
- **Completions** come from carapace. Only add nushell completion scripts for tools carapace does not cover (e.g. zellij).
- **Compilers and measurement tools** are not global: each project's own flake pins them and direnv loads it. The Rust toolchain comes from rust-overlay reading the project's `rust-toolchain.toml` (no global rustup); C++ compilers, the linker (the devshell's `cc`) and any tool whose output is data (`cargo-show-asm`, `cargo-llvm-lines`, `cargo-bloat`, `hyperfine`) are in the same flake. Only workflow tooling belongs in `packages/lang/`. Zellij command panes don't run nu's direnv hook, so layouts start them with `direnv exec .`.
