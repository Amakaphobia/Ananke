{
  config,
  lib,
  paths,
  ...
}:
let
  cfg = config.ananke.profiles.home.shell.config.man;
  helper = import (paths.lib + "/helper.nix") { inherit lib; };
in
{
  options.ananke.profiles.home.shell.config.man = {
    enable = helper.mkDefaultOnOption "Nvim for man pages";
  };

  config = lib.mkIf (config.ananke.profiles.home.cli.nixvim.enable && cfg.enable) {
    home.sessionVariables.MANPAGER = "nvim +Man!";
  };
}
