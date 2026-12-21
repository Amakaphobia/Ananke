{
  config,
  pkgs,
  paths,
  ...
}:
let
  profsys = paths.profiles + "/system";
  profhard = paths.profiles + "/hardware";
in
{
  imports = [
    ./hardware-configuration.nix
    ./hardware-acceleration.nix
    ./disk-config.nix
    ./impermanence.nix

    ./secureBoot.nix
    ./secrets.nix

    (profsys + "/core.nix")
    (profsys + "/desktop.nix")
    (profsys + "/homeNetwork.nix")
    (profsys + "/health.nix")

    (profhard + "/laptop.nix")

    (paths.users + "/akio.nix")
  ];

  config = {
    ananke = {
      profiles = {
        hardware = {
          laptop = {
            enable = true;
            bluetooth.enable = true;
          };
          firmware.enable = true;
        };
        system = {
          core = {
            enable = true;
            locale.ger.enable = true;
            networking.home.enable = true;
            plymouth.enable = true;
          };
          health = {
            enable = true;
          };
          desktop.enable = true;
          desktop.displayManager.ly.autoLoginUser = "akio";

        };
      };
    };

    boot.kernelPackages = pkgs.linuxPackages_latest;
    services.displayManager.defaultSession = "hyprland";

    home-manager.users.akio.ananke.profiles.home.desktop.services.serviceCheck.enable =
      config.ananke.profiles.system.health.enable;

    networking.hostName = "nyx"; # Define your hostname.
    system.stateVersion = "26.05"; # No changerino!
  };
}
