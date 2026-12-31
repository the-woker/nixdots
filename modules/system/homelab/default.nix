{
  lib,
  settings,
  ...
}: let
  homelabServices = [
    "jellyfin"
    "sonarr"
    "radarr"
    "lidarr"
    "prowlarr"
    "seerr"
    "slskd"
    "podman-soularr"
    "vaultwarden"
    "qbittorrent"
    "caddy"
    "i2pd"
    "podman-opengym-api"
    "podman-opengym-web"
    "beszel-hub"
    "forgejo"
    "forgejo-runner-desktop"
  ];
  files = builtins.filter (
    name: lib.hasSuffix ".nix" name && name != "default.nix"
  ) (builtins.attrNames (builtins.readDir ./.));
in {
  imports = map (file: ./${file}) files;
  config = lib.mkIf (settings.hostname == "desktop") {
    systemd.targets.homelab = {
      description = "Desktop Homelab Services";
      wantedBy = ["multi-user.target"];
      wants = map (s: "${s}.service") homelabServices;
    };

    systemd.services = lib.genAttrs homelabServices (_: {
      partOf = ["homelab.target"];
    });
  };
}
