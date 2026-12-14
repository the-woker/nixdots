{
  name = "ratjerky";
  email = "wokerNM@proton.me";
  hostname = "thinkpad";
  confBranch = "thinkpad";
  configH = ./thinkpad.h;
  homeSettings = {
    zen.enable = false;
    zsh.enable = true;
    theme.enable = true;
  };
  systemSettings = {
    tlp.enable = false;
    windows.enable = false;
    disko.enable = true;
    flatpak.enable = false;
    font.enable = true;
    mango.enable = false;
    network.enable = true;
    nvidia.enable = false;
    obs.enable = false;
    sops.enable = true;
    steam.enable = false;
    users.enable = true;
    wireless.enable = true;
  };
}
