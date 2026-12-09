{
  lib,
  config,
  rootPath,
  userEmail,
  userFullName,
  ...
}: {
  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = userFullName;
        email = userEmail;
      };

      # No ui.editor: jj falls back to $VISUAL / $EDITOR (e.g. helix.nix's
      # defaultEditor). Without delta, ui.pager falls back to $PAGER or jj's
      # default (less -FRX).
      ui =
        {
          default-command = "log";
          diff-editor = ":builtin";
        }
        # delta reads its [delta] options from the global git config and needs
        # the git diff format; jj's own color-words is better without it.
        // lib.optionalAttrs config.programs.delta.enable {
          pager = ["delta" "--paging" "never"];
          diff-formatter = ":git";
        };

      revset-aliases = {
        # Empty changes used as todos, see jujutsu/todo.nu
        "todos()" = ''description(substring:"todo(") & mine()'';
      };

      template-aliases = {
        "format_timestamp(timestamp)" = "timestamp.ago()";
      };

      templates = {
        # log_node = '''
        #   coalesce(
        #   if(!self, "🮀"),
        #   if(current_working_copy, "@"),
        #   if(root, "┴"),
        #   if(immutable, "●", "○"),
        #   )
        # ''';

        # op_log_node = 'if(current_operation, "@", "○")';
      };
    };
  };

  programs.nushell = lib.mkIf config.home.shell.enableNushellIntegration {
    extraConfig = ''
      source ${rootPath}/packages/shell/jujutsu/todo.nu
    '';
  };

  # Bookmarks and change id in the prompt (custom.jj)
  programs.starship.settings =
    lib.mkIf config.programs.starship.enable
    (lib.importTOML ./jujutsu/starship.toml);
}
