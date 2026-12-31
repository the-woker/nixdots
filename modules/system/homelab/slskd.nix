{
  config,
  lib,
  settings,
  pkgs,
  ...
}: let
  cfg = settings.systemSettings.arr or {enable = false;};
in {
  config = lib.mkIf (cfg.enable && settings.hostname == "desktop") {
    sops.secrets."slskd-env" = {
      owner = settings.name;
      group = "jellyfin";
      mode = "0400";
    };

    sops.secrets."slskd-api-key" = {
      mode = "0400";
    };

    sops.secrets."lidarr-api-key" = {
      mode = "0400";
    };

    sops.templates."soularr-config.ini" = {
      owner = settings.name;
      group = "jellyfin";
      mode = "0440";
      content = ''
        [Lidarr]
        api_key = ${config.sops.placeholder."lidarr-api-key"}
        host_url = http://localhost:8686/lidarr
        download_dir = /mnt/media/soulseek

        [Slskd]
        api_key = ${config.sops.placeholder."slskd-api-key"}
        host_url = http://localhost:5030
        url_base = /slskd
        download_dir = /downloads
        delete_searches = True
        stalled_timeout = 3600
        [Release Settings]
        use_most_common_tracknum = True
        allow_multi_disc = True
        accepted_countries = Europe,Japan,United Kingdom,United States,[Worldwide]
        accepted_formats = CD,Digital Media,Vinyl

        [Search Settings]
        search_timeout = 15000
        maximum_peer_queue = 50
        minimum_peer_upload_speed = 0
        minimum_filename_match_ratio = 0.8
        allowed_filetypes = flac 24/192,flac 16/44.1,flac,mp3 320,mp3
        ignored_users =
        search_for_tracks = True
        album_prepend_artist = True
        track_prepend_artist = True
        search_type = incrementing_page
        number_of_albums_to_grab = 10
        remove_wanted_on_failure = False
        title_blacklist =
        search_source = missing

        [Download Settings]
        download_filtering = True
        use_extension_whitelist = False
        extensions_whitelist = flac,mp3

        [Logging]
        level = INFO
      '';
    };

    systemd.tmpfiles.rules = [
      "d /mnt/media/soulseek 0775 ${settings.name} jellyfin -"
      "d /mnt/media/soulseek/incomplete 0775 ${settings.name} jellyfin -"
      "d /var/lib/soularr 0775 ${settings.name} jellyfin -"
    ];

    services.slskd = {
      enable = true;
      user = settings.name;
      group = "jellyfin";
      openFirewall = false;
      environmentFile = config.sops.secrets."slskd-env".path;
      settings = {
        web = {
          port = 5030;
          url_base = "/slskd";
          https.disabled = true;
          authentication.disabled = true;
        };
        directories = {
          downloads = "/mnt/media/soulseek";
          incomplete = "/mnt/media/soulseek/incomplete";
        };
        shares.directories = [
          "/mnt/media/music"
        ];
        soulseek = {
          listen_port = 50300;
          diagnostic_level = "None";
        };
      };
    };

    virtualisation.oci-containers.containers.soularr = {
      image = "docker.io/mrusse08/soularr:latest";
      user = "${toString config.users.users.${settings.name}.uid}:${toString config.users.groups.jellyfin.gid}";
      extraOptions = ["--network=host"];
      environment = {
        TZ = "America/Vancouver";
        SCRIPT_INTERVAL = "300";
      };
      volumes = [
        "/mnt/media/soulseek:/downloads"
        "/var/lib/soularr:/data"
      ];
    };

    systemd.services.slskd.after = ["mullvad-setup.service" "sops-nix.service"];

    systemd.services.podman-soularr = {
      after = ["slskd.service" "lidarr.service" "sops-nix.service"];
      wants = ["slskd.service" "lidarr.service"];
      serviceConfig.ExecStartPre = [
        "+${pkgs.coreutils}/bin/install -m 0640 -o ${settings.name} -g jellyfin ${config.sops.templates."soularr-config.ini".path} /var/lib/soularr/config.ini"
      ];
    };
  };
}
