{
  lib,
  pkgs,
  settings,
  ...
}:
with lib; let
  getDir = dir:
    mapAttrs (file: type:
      if type == "directory"
      then getDir "${dir}/${file}"
      else file) (
      builtins.readDir dir
    );

  importAll = dir:
    builtins.filter (file: hasSuffix ".nix" file && file != "default.nix") (
      builtins.attrNames (getDir dir)
    );

  files = map (file: ./${file}) (importAll ./.);
in {
  _module.args.disks = ["/dev/nvme0n1"];
  imports = files ++ [./veila ./font ./homelab];

  programs = {
    dconf.enable = true;
    ccache.enable = true;
    zsh.enable = true;
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        zlib
        vulkan-loader
        vulkan-headers
        vulkan-validation-layers
        stdenv.cc.cc.lib
      ];
    };
  };
  services.earlyoom.enable = true;
  specialisation = lib.mkIf (settings.hostname == "desktop") {
    low-ram.configuration = {
      system.nixos.tags = ["low-ram"];
      systemd.services = {
        jellyfin.enable = lib.mkForce false;
        sonarr.enable = lib.mkForce false;
        radarr.enable = lib.mkForce false;
        prowlarr.enable = lib.mkForce false;
        lidarr.enable = lib.mkForce false;
        seerr.enable = lib.mkForce false;
        slskd.enable = lib.mkForce false;
        podman-soularr.enable = lib.mkForce false;
        vaultwarden.enable = lib.mkForce false;
        qbittorrent.enable = lib.mkForce false;
        caddy.enable = lib.mkForce false;
        i2pd.enable = lib.mkForce false;
        podman-opengym-api.enable = lib.mkForce false;
        podman-opengym-web.enable = lib.mkForce false;
      };
    };
  };
}
