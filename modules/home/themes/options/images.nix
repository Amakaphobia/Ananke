{ config, lib, ... }:
let
  inherit (lib) mkOption types;
  images = config.ananke.profiles.home.theme.images;
in
{
  # create user options for wallpaper and lockscreen
  options.ananke.profiles.home.theme.images = mkOption {
    description = "images used by the theme";
    type = types.submodule {

      options = {
        wallpaper = mkOption {
          type = types.path;
          description = "Wallpaper";
        };

        lockscreen = mkOption {
          type = types.path;
          description = "Lockscreen";
        };
      };
    };
  };

  config.assertions = [
    {
      assertion = builtins.pathExists images.wallpaper;
      message = "Wallpaper does not exist at ${images.wallpaper}";
    }
    {
      assertion = builtins.pathExists images.lockscreen;
      message = "Lockscreen image does not exist at ${images.lockscreen}";
    }
  ];
}
