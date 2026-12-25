{pkgs, ...}: {
  services.jellyfin = {
    enable = true;
    user = "ratjerky";
    openFirewall = false;
  };

  users.users.ratjerky.extraGroups = ["video" "render"];
}
