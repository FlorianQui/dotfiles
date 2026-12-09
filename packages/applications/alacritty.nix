{...}: {
  # Without nushell.nix, Alacritty runs the user's login shell; nushell.nix
  # makes it start nu instead.
  programs.alacritty = {
    enable = true;

    settings = {
      general.live_config_reload = false;
      mouse.hide_when_typing = true;

      window = {
        opacity = 0.9;
        startup_mode = "Maximized";
        decorations = "transparent";
        decorations_theme_variant = "Dark";
        dynamic_title = true;
        option_as_alt = "OnlyLeft";
      };

      scrolling = {
        history = 100000;
        multiplier = 3;
      };

      font = {
        size = 13;
        normal.family = "FiraCode Nerd Font Mono";
        normal.style = "Regular";
        bold.family = "FiraCode Nerd Font Mono";
        bold.style = "Bold";
        italic.family = "FiraCode Nerd Font Mono";
        italic.style = "Italic";
        bold_italic.family = "FiraCode Nerd Font Mono";
        bold_italic.style = "BoldItalic";
      };

      colors = {
        draw_bold_text_with_bright_colors = true;

        primary.background = "#10100E";
        primary.foreground = "#C6C6C4";

        normal.black = "#10100E";
        normal.blue = "#0087BD";
        normal.cyan = "#20B2AA";
        normal.green = "#009F6B";
        normal.magenta = "#9A4EAE";
        normal.red = "#C40233";
        normal.white = "#C6C6C4";
        normal.yellow = "#FFD700";

        bright.black = "#696969";
        bright.blue = "#007FFF";
        bright.cyan = "#00CCCC";
        bright.green = "#03C03C";
        bright.magenta = "#FF1493";
        bright.red = "#FF2400";
        bright.white = "#FFFAFA";
        bright.yellow = "#FDFF00";
      };
    };
  };
}
