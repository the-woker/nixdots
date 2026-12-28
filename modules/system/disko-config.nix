{
  lib,
  settings,
  inputs,
  ...
}: let
  cfg = settings.systemSettings.disko;
  isDesktop = settings.hostname == "desktop";
  mediaDevice = "/dev/disk/by-id/wwn-0x5000cca7ded63fce-part1";
in {
  imports = [
    inputs.disko.nixosModules.disko
  ];

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      disko.devices = {
        disk = {
          main = {
            type = "disk";
            device = "/dev/nvme0n1";
            content = {
              type = "gpt";
              partitions = {
                ESP = {
                  size = "1G";
                  type = "EF00";
                  content = {
                    type = "filesystem";
                    format = "vfat";
                    mountpoint = "/boot";
                    mountOptions = ["umask=0077"];
                  };
                };
                root = {
                  content = {
                    type = "filesystem";
                    format = "ext4";
                    mountpoint = "/";
                  };
                };
              };
            };
          };
        };
      };
    })

    (lib.mkIf isDesktop {
      fileSystems."/mnt/media" = {
        device = mediaDevice;
        fsType = "ext4";
        options = [
          "defaults"
          "noatime"
          "nofail"
          "x-systemd.device-timeout=5s"
        ];
      };

      services.udev.extraRules = ''
        ACTION=="add", SUBSYSTEM=="block", ENV{ID_WWN}=="0x5000cca7ded63fce", ENV{DEVTYPE}=="partition", TAG+="systemd", ENV{SYSTEMD_WANTS}="mnt-media.mount"
      '';
    })
  ];
}
