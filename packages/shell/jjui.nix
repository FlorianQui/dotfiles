{
  lib,
  config,
  ...
}: let
  # jjui captures jj's output, so jj never starts ui.pager and the preview
  # shows the raw :git diff. Pipe it through delta here instead.
  # jjui substitutes the placeholders, passed to sh as $1 (pane width) and
  # the jj arguments ("$@" after shift).
  jjuiDelta = args:
    [
      "util"
      "exec"
      "--"
      "sh"
      "-c"
      ''w=$1; shift; jj "$@" --color always | delta --paging never --width "$w"''
      "sh"
      "$preview_width"
    ]
    ++ args;
in {
  # A frontend for jj: fail the build instead of installing it without jj
  assertions = [
    {
      assertion = config.programs.jujutsu.enable;
      message = "jjui.nix: jjui needs jj, import jujutsu.nix too.";
    }
  ];

  # TUI, used in the zellij layouts
  programs.jjui = {
    enable = true;
    # Without delta, keep jjui's own preview commands
    settings.preview = lib.mkIf config.programs.delta.enable {
      revision_command = jjuiDelta ["show" "-r" "$change_id"];
      file_command = jjuiDelta ["diff" "-r" "$change_id" "$file"];
    };
  };
}
