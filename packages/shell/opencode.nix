# OpenCode: terminal AI agent (https://opencode.ai).
# No provider configured yet: the plan is a local Mistral model served by
# Ollama.
{...}: {
  programs.opencode = {
    enable = true;
    settings = {
      # Nix pins the version: don't let opencode replace itself.
      autoupdate = false;
    };
  };
}
