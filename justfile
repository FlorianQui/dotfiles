hostname := `hostname -s`
username := `whoami`

# List recipes
default:
    @just --list

#### EDIT ####

# Open the dotfiles zellij layout
edit:
    zellij --layout ./.zellij/layout.kdl

# The flake is read from git, which only sees files jj has snapshotted into
# the index: run a jj command first so newly created files are included.
_snapshot:
    @jj status > /dev/null

#### NIX-DARWIN ####

# Build the nix-darwin config without activating it
[macos]
build target_host=hostname *flags: _snapshot
    nh darwin build . --hostname {{target_host}} {{flags}}

# Build with --show-trace to debug evaluation errors
[macos]
trace target_host=hostname: (build target_host "-- --show-trace")

# Build, show the package diff, and activate
[macos]
switch target_host=hostname *flags: _snapshot
    nh darwin switch . --hostname {{target_host}} {{flags}}

#### HOME-MANAGER (standalone, e.g. Ubuntu) ####
# Requires a homeConfigurations.<user> output in flake.nix

[linux]
build-home target_user=username *flags: _snapshot
    nh home build . --configuration {{target_user}} {{flags}}

[linux]
switch-home target_user=username *flags: _snapshot
    nh home switch . --configuration {{target_user}} {{flags}}

#### MAINTENANCE ####

# Update all flake inputs, or only the given ones
update *inputs:
    nix flake update {{inputs}}

# Format all nix files
fmt:
    nix fmt .

#### INSTALLER ####

# First-time nix-darwin install. The Mac's hostname isn't set until this runs,
# so the config is named explicitly (a darwinConfigurations entry in flake.nix).
[macos]
install target_host:
    sudo nix --extra-experimental-features 'nix-command flakes' \
        run nix-darwin/master#darwin-rebuild -- switch --flake .#{{target_host}}
