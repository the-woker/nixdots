{
  inputs,
  settings,
  pkgs,
  ...
}: {
  "${settings.name}" = inputs.home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    extraSpecialArgs = {
      inherit
        inputs
        settings
        ;
    };
    modules = [
      inputs.sops-nix.homeManagerModules.sops
      ./home.nix
    ];
  };
}
