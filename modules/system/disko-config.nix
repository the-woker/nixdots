{
  lib,
  settings,
  inputs,
  ...
}: let
  cfg = settings.systemSettings.disko;
in {
  imports = [
    inputs.disko.nixosModules.disko
  ];
  config = lib.mkIf cfg.enable {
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
        jellyfin-media = {
          type = "disk";
          device = "/dev/disk/by-id/wwn-0x5000cca7ded63fce";
          content = {
            type = "gpt";
            partitions = {
              media = {
                size = "100%";
                content = {
                  type = "filesystem";
                  format = "ext4";
                  mountpoint = "/mnt/media";
                  mountOptions = [
                    "defaults"
                    "noatime"
                    "nofail"
                  ];
                };
              };
            };
          };
        };
      };
    };
  };
}
