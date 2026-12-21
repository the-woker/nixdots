{
  pkgs,
  inputs,
  lib,
  settings,
  ...
}: {
  boot = {
    consoleLogLevel = 3;
    kernelModules = [];
    initrd = {
      kernelModules = [];
      availableKernelModules = [];
    };

    kernelParams = [
      "quiet"
      "splash"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
    ];
    kernelPackages = pkgs.linuxPackages_latest;

    loader = {
      systemd-boot.enable = false;
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot";
      };
      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
        # useOSProber = true;
        default = 0;
        splashImage = null;
        theme = "${inputs.grub}/berserk";
        configurationLimit = 5;
        extraEntries = lib.mkIf settings.systemSettings.windows.enable ''
          menuentry "Windows" --class windows11 {
            insmod part_gpt
            insmod fat
            insmod search_fs_uuid
            insmod chain
            search --fs-uuid --set=root 7082-DAFE
            chainloader /EFI/Microsoft/Boot/bootmgfw.efi
          }
        '';
      };
    };
  };
}
