{ config, lib, ... }:
{
  options = {
    bash.enable = lib.mkEnableOption "enable bash module";
  };
  config = lib.mkIf config.bash.enable {
    home.shell.enableBashIntegration = true;
    programs.bash = {
      enable = true;
    };
  };
}
