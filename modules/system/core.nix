{
  settings,
  pkgs,
  lib,
  ...
}: {
  nixpkgs.config.allowUnfree = true;

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  boot.tmp = lib.mkIf (settings.hostname == "desktop") {
    useTmpfs = true;
    tmpfsSize = "16G";
  };
  nix = {
    package = pkgs.lix;

    optimise = {
      automatic = true;
      dates = ["weekly"];
    };

    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      extra-deprecated-features = [
        "or-as-identifier"
      ];

      max-jobs =
        if settings.hostname == "desktop"
        then 10
        else "auto";
      cores = 0; #

      min-free = 1073741824;
      max-free = 10737418240;

      http-connections =
        if settings.hostname == "desktop"
        then 50
        else 25;
      max-substitution-jobs =
        if settings.hostname == "desktop"
        then 32
        else 16;
      connect-timeout = 15;
      stalled-download-timeout = 60;
      fallback = true;

      eval-cache = true;
      builders-use-substitutes = true;
      keep-outputs = true;
      keep-derivations = true;

      extra-sandbox-paths = ["/var/cache/ccache"];

      trusted-users = ["root" "@wheel" "forgejo-runner"];
    };

    daemonCPUSchedPolicy = "other";
    daemonIOSchedClass = "best-effort";
    daemonIOSchedPriority = 0;
  };
  time.timeZone = "America/Vancouver";

  networking.hostName = "${settings.hostname}";

  system.stateVersion = "26.11";

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = "/home/${settings.name}/nixdots";
  };

  systemd.coredump.settings.Coredump = {
    MaxUse = "500M";
  };
  services.tlp = {
    enable = settings.systemSettings.tlp.enable;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      START_CHARGE_THRESH_BAT0 = 75;
      STOP_CHARGE_THRESH_BAT0 = 95;
    };
  };

  environment = {
    sessionVariables = {
      WLR_DRM_NO_ATOMIC = "1";
      WLR_NO_HARDWARE_CURSORS = "1";
      GBM_BACKEND = "nvidia-drm";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      NIXOS_OZONE_WL = "1";
    };
    loginShellInit = ''
      if [ "$(tty)" = /dev/tty1 ]; then
        exec mango -c ~/.config/mango/config.toml
      fi
    '';
  };

  security.polkit.enable = true;

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (
        subject.isInGroup("wheel") &&
        (
          action.id == "org.freedesktop.login1.power-off" ||
          action.id == "org.freedesktop.login1.power-off-multiple-sessions" ||
          action.id == "org.freedesktop.login1.reboot" ||
          action.id == "org.freedesktop.login1.reboot-multiple-sessions"
        )
      ) {
        return polkit.Result.YES;
      }
    });
  '';
}
