{
  inputs,
  settings,
  lib,
  pkgs,
  ...
}: let
  cfg = settings.systemSettings.jellyfin;
  customCss = "@import url('/web/ui/abyss.css'); @import url('/web/ui/abyss-lite.css');";
  lanSubnet = "192.168.1.96/24";
in {
  config = lib.mkIf cfg.enable {
    nixpkgs.overlays = [inputs.jellyfin-theme.overlays.default];

    services.jellyfin = {
      enable = true;
      user = settings.name;
      openFirewall = false;
    };

    systemd.services.jellyfin.preStart = ''
            BRANDING="/var/lib/jellyfin/config/branding.xml"

            if [ ! -f "$BRANDING" ]; then
              cat > "$BRANDING" << EOF
      <?xml version="1.0" encoding="utf-8"?>
      <BrandingOptions xmlns:xsi="http://w3.org" xmlns:xsd="http://w3.org">
        <LoginDisclaimer />
        <CustomCss>${customCss}</CustomCss>
        <SplashscreenEnabled>false</SplashscreenEnabled>
      </BrandingOptions>
      EOF
            elif grep -q "<CustomCss" "$BRANDING"; then
              ${pkgs.gnused}/bin/sed -i "s|<CustomCss[^>]*>.*</CustomCss>|<CustomCss>${customCss}</CustomCss>|g" "$BRANDING"
            else
              ${pkgs.gnused}/bin/sed -i "s|</BrandingOptions>|  <CustomCss>${customCss}</CustomCss>\n</BrandingOptions>|g" "$BRANDING"
            fi
    '';

    users.users.ratjerky.extraGroups = ["video" "render" "jellyfin"];
    networking.firewall.extraStopCommands = ''
      iptables -D nixos-fw -s ${lanSubnet} -p tcp --dport 8096 -j ACCEPT 2>/dev/null || true
    '';
    systemd.tmpfiles.rules =
      if settings.hostname == "desktop"
      then [
        "d /mnt/media 0775 ${settings.name} jellyfin -"
        "d /mnt/media/movies 0775 ${settings.name} jellyfin -"
        "d /mnt/media/shows 0775 ${settings.name} jellyfin -"
        "d /mnt/media/music 0775 ${settings.name} jellyfin -"
      ]
      else [];
  };
}
