{
  userFullName,
  userEmail,
  ...
}: {
  programs.git = {
    enable = true;

    ignores = [
      ".DS_Store"
      # Claude Code per-user local files
      "**/.claude/settings.local.json"
      "**/CLAUDE.local.md"
    ];

    settings = {
      user = {
        name = userFullName;
        email = userEmail;
      };
      init.defaultBranch = "main";
      merge.conflictStyle = "zdiff3";
      diff.colorMoved = "default";
    };
  };
}
