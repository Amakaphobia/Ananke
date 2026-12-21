{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.ananke.profiles.system.core.plymouth;

  size = "256x256";
  color = "#74c7ec";

  logo =
    pkgs.runCommand "nyx-snowflake.png"
      {
        nativeBuildInputs = [ pkgs.imagemagick ];
      }
      ''
        magick \
          "${pkgs.nixos-icons}/share/icons/hicolor/${size}/apps/nix-snowflake-white.png" \
          -channel RGB \
          -fill '${color}' \
          -colorize 100 \
          +channel \
          PNG32:"$out"
      '';
in
{
  options.ananke.profiles.system.core.plymouth = {
    enable = lib.mkEnableOption "plymouth";
  };

  config = lib.mkIf cfg.enable {
    boot.plymouth = {
      enable = true;

      theme = "catppuccin-mocha";

      themePackages = [
        (pkgs.catppuccin-plymouth.override {
          variant = "mocha";
        })
      ];

      inherit logo;
    };

    boot.kernelParams = [
      "quiet"
      "systemd.show_status=auto"
    ];
  };
}
