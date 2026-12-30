{
  config,
  settings,
  lib,
  ...
}: let
  cfg = settings.systemSettings.wireless;
in {
  config = lib.mkIf cfg.enable {
    hardware = {
      xone.enable = true;
      xpadneo.enable = true;
      bluetooth = {
        enable = true;
        powerOnBoot = true;
        settings = {
          Policy = {
            AutoEnable = true;
          };
          General = {
            experimental = true; # show battery

            Privacy = "device";
            JustWorksRepairing = "always";
            Class = "0x000100";
            FastConnectable = true;
          };
        };
      };
    };
    boot = {
      extraModulePackages = with config.boot.kernelPackages; [xpadneo];
      extraModprobeConfig = ''
        options bluetooth disable_ertm=Y
        options snd_hda_intel power_save=0
      '';
    };

    security.rtkit.enable = true;
    services = {
      pipewire = {
        wireplumber.extraConfig."10-bluez" = {
          "monitor.bluez.properties" = {
            "bluez5.enable-sbc-xq" = true;
            "bluez5.enable-msbc" = true;
            "bluez5.codecs" = [
              "ldac"
              "aptx"
              "aptx_hd"
              "aac"
              "sbc"
            ];
          };
        };
        enable = true;
        alsa = {
          enable = true;
          support32Bit = true;
        };
        pulse.enable = true;
      };
      blueman.enable = true;
      avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;

        settings = {
          publish = {
            disable-publishing = false;
            disable-user-service-publishing = false;
            publish-addresses = true;
            publish-workstation = true;
          };
        };
      };
    };
  };
}
