{
  pkgs,
  utils,
  ...
}:
{
  fileSystems."/persist".neededForBoot = true;

  environment.persistence."/persist" = {
    hideMounts = true;

    directories = [
      "/var/log"
      "/var/lib/nixos"
      "/var/lib/bluetooth"
      "/var/lib/fwupd"
      "/var/lib/power-profiles-daemon/"
      "/var/lib/systemd/coredump"
      "/etc/NetworkManager/system-connections"
      {
        directory = "/var/lib/sbctl";
        user = "root";
        group = "root";
        mode = "0700";
      }
    ];

    files = [
      "/etc/machine-id"
    ];
  };
  boot.initrd.systemd.services.root-reset = {
    description = "Rotate ephemeral Btrfs root";

    unitConfig.DefaultDependencies = false;

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };

    requiredBy = [ "initrd.target" ];

    before = [ "sysroot.mount" ];

    requires = [
      "${utils.escapeSystemdPath "/dev/nyx/root"}.device"
    ];

    after = [
      "${utils.escapeSystemdPath "/dev/nyx/root"}.device"

      # Let hibernation resume before touching the root filesystem.
      "local-fs-pre.target"
    ];

    path = [
      pkgs.btrfs-progs
      pkgs.coreutils
      pkgs.util-linux
    ];

    script = ''
      set -eu

      mountpoint=/btrfs_tmp
      device=/dev/nyx/root

      mkdir -p "$mountpoint"
      mount -t btrfs -o subvolid=5 "$device" "$mountpoint"
      trap 'umount "$mountpoint"' EXIT

      ${builtins.readFile ../../scripts/tools/rotate-root.sh}

      rotate_root "$mountpoint" "$(date +%s)"
    '';
  };
}
