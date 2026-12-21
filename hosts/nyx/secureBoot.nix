{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    sbctl
    openssl
    sbsigntool
    efibootmgr
  ];

  # Disable Ananke's standard systemd-boot configuration.
  ananke.profiles.system.core.systemdBoot.enable = false;

  boot = {
    loader = {
      efi.canTouchEfiVariables = true;
      systemd-boot.enable = false;

      # Allow sufficient time to select recovery generations.
      timeout = 5;
    };

    lanzaboote = {
      enable = true;

      # Runtime location of the persistent signing keys.
      pkiBundle = "/var/lib/sbctl";

      # Preserve our existing generation retention policy.
      configurationLimit = 10;

      # Refuse unsigned boot artifacts.
      allowUnsigned = false;

      # Key management remains a manual operation.
      autoGenerateKeys.enable = false;
      autoEnrollKeys.enable = false;

      # Reserved for a future TPM implementation.
      measuredBoot.enable = false;

      # Prevent interactive kernel command-line editing.
      settings.editor = false;
    };
  };
}
