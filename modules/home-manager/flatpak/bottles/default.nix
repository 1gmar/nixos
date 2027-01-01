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
        "flathub:app/${app-id}//stable:fc2d4e99dd902ae39d3b5fe2bf65a97e089a644e9053c26d7a073881f59d9cfa"
      ];
    };
  };
}
