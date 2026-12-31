{
  config,
  lib,
  settings,
  ...
}: let
  cfg = settings.systemSettings.arr or {enable = false;};
in {
  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.rules =
      if settings.hostname == "desktop"
      then [
        "d /mnt/media/torrents 0775 ${settings.name} jellyfin -"
        "d /mnt/media/torrents/sonarr 0775 ${settings.name} jellyfin -"
        "d /mnt/media/torrents/radarr 0775 ${settings.name} jellyfin -"
        "d /mnt/media/shows 0775 ${settings.name} jellyfin -"
        "d /mnt/media/movies 0775 ${settings.name} jellyfin -"
        "d /mnt/media/torrents/lidarr 0775 ${settings.name} jellyfin -"
        "d /mnt/media/music 0775 ${settings.name} jellyfin -"
      ]
      else [];

    services.sonarr = {
      enable = true;
      user = settings.name;
      group = "jellyfin";
      openFirewall = false;
      settings = {
        server = {
          port = 8989;
          urlbase = "/sonarr";
        };
        auth = {
          method = "External";
          required = "DisabledForLocalAddresses";
        };
      };
    };

    services.radarr = {
      enable = true;
      user = settings.name;
      group = "jellyfin";
      openFirewall = false;
      settings = {
        server = {
          port = 7878;
          urlbase = "/radarr";
        };
        auth = {
          method = "External";
          required = "DisabledForLocalAddresses";
        };
      };
    };
    services.lidarr = {
      enable = true;
      user = settings.name;
      group = "jellyfin";
      openFirewall = false;
      settings = {
        server = {
          port = 8686;
          urlbase = "/lidarr";
        };
        auth = {
          method = "External";
          required = "DisabledForLocalAddresses";
        };
      };
    };

    virtualisation.oci-containers.containers.byparr = {
      image = "ghcr.io/thephaseless/byparr:latest";
      ports = ["127.0.0.1:8191:8191"];
      extraOptions = [
        "--shm-size=1g"
        "--tmpfs=/tmp:exec,mode=1777,size=1G"
      ];
    };
    services.prowlarr = {
      enable = true;
      openFirewall = false;
      settings = {
        server = {
          port = 9696;
          urlbase = "/prowlarr";
        };

        auth = {
          method = "External";
          required = "DisabledForLocalAddresses";
        };
      };
    };

    services.seerr = {
      enable = true;
      openFirewall = false;
    };
  };
}
