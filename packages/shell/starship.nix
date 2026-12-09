{lib, ...}: {
  programs.starship = {
    enable = true;

    # Shared by every user. Edited as TOML, loaded as module settings so a user
    # can override single keys from their own modules (lib.mkForce for plain
    # values and lists: lists from several modules are concatenated).
    settings = lib.importTOML ./starship/config.toml;
  };
}
