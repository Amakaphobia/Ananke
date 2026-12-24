{
  config,
  lib,
  paths,
  pkgs,
  ...
}:
let
  cfg = config.ananke.profiles.home.shell.addons;
  helper = import (paths.lib + "/helper.nix") { inherit lib; };
in
{
  options.ananke.profiles.home.shell.addons.television = {
    enable = helper.mkDefaultOnOption "television";
  };

  config = lib.mkIf (cfg.enable && cfg.television.enable) {
    programs.television = {
      enable = true;

      extraPackages = with pkgs; [
        fd
        bat
        ripgrep
        jq
        git
      ];

      settings = {
        tick_rate = 50;
        default_channel = "files";

        history_size = 200;
        global_history = false;

        ui = {
          ui_scale = 90;
          orientation = "landscape";
          theme = "catppuccin";

          input_bar = {
            position = "top";
            prompt = "> ";
            border_type = "rounded";
          };

          results_panel = {
            border_type = "rounded";
          };

          preview_panel = {
            size = 60;
            scrollbar = true;
            border_type = "rounded";
            hidden = false;
          };

          status_bar = {
            hidden = false;
          };

          help_panel = {
            hidden = true;
            show_categories = true;
          };

          remote_control = {
            show_channel_descriptions = true;
            sort_alphabetically = true;
          };
        };

      };
    };
  };
}
