{lib, ...}: {
  services.jellyfin = {
    enable = true;
    user = "ratjerky";
    openFirewall = false;
  };

  users.users.ratjerky.extraGroups = ["video" "render"];

  systemd.services.jellyfin.serviceConfig = {
    PrivateDevices = lib.mkForce false;
    DevicePolicy = lib.mkForce "auto";
    DeviceAllow = lib.mkForce [];
    SystemCallFilter = lib.mkForce [];
  };
}
