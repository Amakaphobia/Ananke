{
  pkgs,
  config,
  lib,
  ...
}:
let
  cfg = config.ananke.profiles.home.dev.intellij;
in
{
  options.ananke.profiles.home.dev.intellij.enable =
    lib.mkEnableOption "IntelliJ IDEA with the Ananke theme";

  config = lib.mkIf cfg.enable {

    home.packages = [ pkgs.intellij-idea ];
  };
}
