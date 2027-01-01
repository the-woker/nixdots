{
  name = "ratjerky";
  email = "wokerNM@proton.me";
  hostname = "thinkpad";

  homeSettings = {
    zsh.enable = true;
    theme.enable = true;
    wallpaper.enable = true;
    terminal = "foot";
    hypr.enable = true;
  };

  systemSettings = {
    arr.enable = false;
    beszel.enable = false;
    caddy.enable = false;
    disko.enable = true;
    flatpak.enable = false;
    font.enable = true;
    forgejo.enable = false;
    jellyfin.enable = false;
    mango.enable = false;
    mullvad.enable = true;
    network.enable = true;
    norgb.enable = false;
    nvidia.enable = false;
    obs.enable = false;
    opengym.enable = false;
    qbittorrent.enable = false;
    sops.enable = true;
    steam.enable = true;
    tailscale.enable = true;
    tlp.enable = false;
    users.enable = true;
    vaultwarden.enable = false;
    windows.enable = false;
    wireless.enable = true;
  };
}
