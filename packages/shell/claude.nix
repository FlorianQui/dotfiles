# Claude Code configuration. The binary is not from Nix: the native installer
# (~/.local/bin/claude) keeps it on the latest release and updates itself;
# Nix-packaged builds lag upstream and turn auto-update off.
{
  config,
  lib,
  pkgs,
  rootPath,
  username,
  ...
}: let
  claude = "${config.home.homeDirectory}/.local/bin/claude";
in {
  # Install the native binary on activation when it is missing. Once there it
  # updates itself, so later switches skip this. A failed install (offline...)
  # only warns: it must not abort the rest of the activation.
  home.activation.installClaudeCode = lib.hm.dag.entryAfter ["writeBoundary"] ''
    if [ ! -x "${claude}" ]; then
      echo "Installing Claude Code with the native installer..."
      # /usr/bin:/bin for shasum, uname and sysctl on macOS
      PATH="${lib.makeBinPath (with pkgs; [bash curl coreutils gnused gnugrep])}:/usr/bin:/bin" \
        run ${pkgs.bash}/bin/bash -c '${pkgs.curl}/bin/curl -fsSL https://claude.ai/install.sh | bash' \
        || warnEcho "Claude Code install failed; it will be retried on the next switch"
    fi
  '';

  programs.claude-code = {
    enable = true;
    package = null;

    # Pinned: with stateVersion >= 26.11 the default can move to XDG, and the
    # native CLI reads ~/.claude
    configDir = "${config.home.homeDirectory}/.claude";

    # Merged into a writable settings.json on activation rather than linked
    # read-only, so /config, plugin installs and app state keep working.
    # Declared keys win on every switch; removing one here leaves it in the file.
    mutableSettings = true;
    settings = lib.importJSON (rootPath + "/users/${username}/claude/settings.json");

    commandsDir = ./claude/commands;
  };
}
