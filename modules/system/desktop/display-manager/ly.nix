{ config, lib, ... }:
let
  cfg = config.ananke.profiles.system.desktop.displayManager.ly;
in
{
  options.ananke.profiles.system.desktop.displayManager.ly = {
    enable = lib.mkEnableOption "ly";

    autoLoginUser = lib.mkOption {
      type = lib.types.nullOr lib.types.nonEmptyStr;
      default = null;
      description = "User to sign in when Ly starts. Leave unset for manual login.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.displayManager.autoLogin = lib.mkIf (cfg.autoLoginUser != null) {
      enable = true;
      user = cfg.autoLoginUser;
    };

    # Ly forwards empty input during autologin. Keep the regular login PAM
    # service (also used by console logins) strict for manual authentication.
    security.pam.services.login.allowNullPassword =
      lib.mkIf config.services.displayManager.autoLogin.enable (lib.mkForce false);

    services.displayManager.ly = {
      enable = true;

      settings = {
        # Goddess of Night. Keep the centre clear even on a small TTY.
        animation = "lua";
        lua_animation_file = "${./night.lua}";
        animation_frame_delay = 125;

        # Native console colours. The starfield uses the same eight-colour mode.
        full_color = false;
        bg = "0x0001"; # black
        fg = "0x0008"; # white
        error_fg = "0x0002"; # red

        bigclock = "none";
        clock = "%H:%M";
        corner_top_right = "clock";
        corner_bottom_left = "shutdown";
        # Empty groups avoid relying on how INI readers handle blank values.
        corner_top_left = "[]";
        corner_bottom_right = "[]";
        edge_margin = 1;

        hide_borders = true;
        blank_box = true;
        initial_info_text = "";
        input_len = 24;
        margin_box_h = 1;
        margin_box_v = 0;

        default_input = "password";
        # Autologin submits an empty field. PAM checks manual logins.
        allow_empty_password = config.services.displayManager.autoLogin.enable;
        clear_password = true;
        # Ly uses the literal INI token null to hide all password feedback.
        asterisk = "null";
        show_password_key = "null";
        auth_fails = 0;

        shutdown_key = "F1";
        restart_key = "null";
        brightness_up_key = "null";
        brightness_down_key = "null";
      };
    };
  };
}
