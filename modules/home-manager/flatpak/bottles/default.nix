{
  config,
  lib,
  ...
}:
let
  app-id = "com.usebottles.bottles";
in
{
  options.flatpak.bottles = {
    enable = lib.mkEnableOption "enable bottles module";
  };
  config = lib.mkIf config.flatpak.bottles.enable {
    home.file.".var/app/${app-id}/config/fontconfig/fonts.conf".source = ./fonts.conf;
    services.flatpak = {
      overrides.${app-id}.Context.filesystems = [
        "/nix/store/:ro"
        "xdg-data/applications:create"
        "xdg-desktop:create"
      ];
      packages = [
        "flathub:app/${app-id}//stable:fdc78f6089d23f2d2e688b162936e4d580c384bf47f048dbd06a0a7c7ec6be33"
      ];
    };
  };
}
