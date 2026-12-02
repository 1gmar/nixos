{
  config,
  lib,
  ...
}:
let
  app-id = "com.github.geigi.cozy";
in
{
  options.flatpak.cozy = {
    enable = lib.mkEnableOption "enable cozy module";
  };
  config = lib.mkIf config.flatpak.cozy.enable {
    home.file.".var/app/${app-id}/config/fontconfig/fonts.conf".source = ./fonts.conf;
    services.flatpak = {
      overrides.${app-id}.Context.filesystems = [
        "/nix/store/:ro"
      ];
      packages = [
        "flathub:app/${app-id}//stable:442ea66bebe058bba0dadd9ec93cdc9f3b4d9adea0f7f60316c73903a767beca"
      ];
    };
  };
}
