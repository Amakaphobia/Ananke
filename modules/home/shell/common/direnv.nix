{
  config,
  lib,
  paths,
  ...
}:
let
  cfg = config.ananke.profiles.home.shell.addons;
  helper = import (paths.lib + "/helper.nix") { inherit lib; };
in
{
  options.ananke.profiles.home.shell.addons.direnv = {
    enable = helper.mkDefaultOnOption "direnv";
  };

  config = lib.mkIf (cfg.enable && cfg.direnv.enable) {
    programs.direnv = {
      nix-direnv.enable = true;
      enable = true;
    };

  };
}
