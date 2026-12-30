{pkgs, ...}: let
  addonId = "{446900e4-71c2-419f-a6a7-df9c091e268b}";
  bitwarden-xpi = pkgs.stdenv.mkDerivation {
    pname = "bitwarden-firefox";
    version = "latest";
    src = pkgs.fetchurl {
      url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
      sha256 = "sha256-oN2G06qsSsGHynoo15tK+gd2iooO9dwMK+LdJsvMraA=";
    };
    dontUnpack = true;
    passthru = {
      inherit addonId;
    };
    installPhase = ''
      mkdir -p "$out/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}"
      cp "$src" "$out/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}/${addonId}.xpi"
    '';
  };
in {
  programs.librewolf = {
    enable = true;
    profiles.default = {
      id = 0;
      isDefault = true;
      settings = {
        "extensions.autoDisableScopes" = 0;
        "privacy.sanitize.sanitizeOnShutdown" = true;
        "privacy.clearOnShutdown_v2.browsingHistoryAndDownloads" = true;
        "privacy.clearOnShutdown_v2.formdata" = true;
        "privacy.clearOnShutdown.history" = true;
        "privacy.clearOnShutdown.downloads" = true;
        "privacy.clearOnShutdown.formData" = true;
      };
      extensions.packages = [bitwarden-xpi];
    };
    policies = {
      PasswordManagerEnabled = false;
      DNSOverHTTPS = {
        Enabled = false;
        Locked = true;
      };
      "3rdparty" = {
        Extensions = {
          "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
            environment = {
              base = "https://desktop.tailda839b.ts.net:8443";
            };
          };
        };
      };
    };
  };
}
