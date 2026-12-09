# dotfiles

macOS configuration with Nix flakes, [nix-darwin](https://github.com/nix-darwin/nix-darwin) and [home-manager](https://github.com/nix-community/home-manager). Each Mac is a `darwinConfigurations.<hostname>` entry in `flake.nix`; see `CLAUDE.md` for the layout and conventions.

Version control is [Jujutsu](https://jj-vcs.github.io/jj/) (`jj`), colocated with git.

## New Mac setup

### 0. Declare the Mac

On a machine that already has the repo, check that `flake.nix` has an entry for the new Mac (`fq-macbook`, `vl-macbook`...) and note its `hostname` and `username`. For a new user, add `users/<username>/` (copy an existing one) and push.

### 1. Create the macOS user

In the macOS Setup Assistant, set the **account name** (the short name, not the full name) to the entry's `username`. The config expects the home folder at `/Users/<username>`, and nix-darwin doesn't create or rename the account. Changing the account name later is painful, so get it right here.

Then update macOS and sign in with your Apple ID (App Store).

### 2. Install Homebrew

Install [Homebrew](https://brew.sh). It also installs the Xcode Command Line Tools. nix-darwin uses Homebrew for casks (Raycast, WhatsApp, Vorssaint...) but doesn't install it, and the first switch fails without it.

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### 3. Install Nix

Use the official installer ([nixos.org/download](https://nixos.org/download)):

```sh
sh <(curl -L https://nixos.org/nix/install)
```

Don't use the Determinate installer. This config manages the Nix daemon itself (`nix.package` in `hosts/common.nix`), which conflicts with Determinate Nix.

Open a new terminal afterwards so `nix` is on `PATH`.

### 4. Get the repo and install

`jj` and `just` aren't installed yet, so take them from a temporary Nix shell:

```sh
nix shell nixpkgs#jujutsu nixpkgs#just --extra-experimental-features 'nix-command flakes'
jj git clone --colocate <repo-url> ~/dotfiles
cd ~/dotfiles
just install <hostname>   # e.g. just install fq-macbook
```

`install` takes the **hostname** (the `flake.nix` entry), not the username. The new Mac's hostname is still the one macOS picked, so the config has to be named explicitly.

This sets the hostname, installs packages, Homebrew casks, fonts and Claude Code, and applies the macOS defaults. If it stops on a file that already exists in `/etc` (e.g. `/etc/zshrc`, `/etc/nix/nix.conf`), rename it with a `.before-nix-darwin` suffix as the message says and run it again. Files in `$HOME` are moved aside automatically (`*.hm-backup`).

Log out and back in (or reboot) so the Dock, keyboard and login-window settings all apply.

### 5. After the install

From now on, open Alacritty (it starts nushell) and use `just`:

```sh
just switch   # build, show the package diff, activate
just update   # update flake inputs
```

Manual steps that stay out of Nix (accounts, secrets, permissions):

- **Claude Code**: run `claude` and log in.
- **Firefox**: sign in to Firefox Sync if wanted; extensions and settings come from `packages/applications/firefox.nix`.
- **Finicky**: set it as the default browser in System Settings (macOS asks for confirmation, so Nix can't do it).
- **Raycast, Vorssaint**: grant the Accessibility and other permissions macOS asks for. Import Vorssaint's settings from `users/<username>/vorssaint/settings.plist` (Vorssaint → Settings → import).
- **WhatsApp, Discord**: sign in.
- **Menu bar**: re-add the controls added by hand (Screenshot, Calculator); macOS stores them in a way Nix can't declare.
- **Firewall**: macOS asks once per app that listens for connections.

## Day to day

| Command | What it does |
| --- | --- |
| `just switch [host]` | Build, show the diff and activate |
| `just build [host]` | Build without activating |
| `just trace [host]` | Build with `--show-trace` |
| `just update [inputs...]` | Update all or some flake inputs |
| `just fmt` | Format nix files (alejandra) |
| `just edit` | Open the dotfiles zellij layout |
| `just install <host>` | First install on a new Mac |
