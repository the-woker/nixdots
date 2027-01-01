{
  lib,
  config,
  settings,
  ...
}: let
  dirEntries = builtins.readDir ./.;

  files = lib.pipe dirEntries [
    (lib.filterAttrs (
      name: type:
        type
        == "regular"
        && lib.hasSuffix ".nix" name
        && !(builtins.elem name ["default.nix" "foot.nix" "ghostty.nix"])
    ))
    builtins.attrNames
    (map (file: ./${file}))
  ];
in {
  imports =
    files
    ++ [./fastfetch ./hypr]
    ++ lib.optionals (builtins.elem settings.homeSettings.terminal ["ghostty" "foot"]) [
      ./${settings.homeSettings.terminal}.nix
    ];
}
