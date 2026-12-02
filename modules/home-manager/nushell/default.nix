{
  config,
  lib,
  pkgs,
  ...
}:
let
  vividExe = lib.getExe pkgs.vivid;
in
{
  options.nushell = {
    enable = lib.mkEnableOption "enable nushell module";
  };
  config = lib.mkIf config.nushell.enable {
    home = {
      packages = [
        (pkgs.writers.makeScriptWriter {
          interpreter = "${lib.getExe pkgs.nushell} --stdin";
        } "/bin/docker-logs-decorator" (builtins.readFile ./docker-logs-decorator.nu))
      ];
      shell.enableNushellIntegration = true;
    };
    nixvim.extensions.languages.nushell.enable = true;
    programs = {
      kitty.settings.shell = "${config.home.profileDirectory}/bin/nu";
      nushell = {
        enable = true;
        environmentVariables = {
          LS_COLORS =
            lib.hm.nushell.mkNushellInline # nu
              ''
                if $env.TERM == 'linux' {
                    ${vividExe} -m 8-bit generate solarized-light
                  } else {
                    ${vividExe} generate solarized-light
                  } 
              '';
        };
        extraConfig = lib.mkMerge [
          (lib.mkBefore # nu
            ''
              use ${./nix.nu} *
              use ${./prompt.nu}
              use ${./solarized-light.nu}
              source ${./keybindings.nu}
            ''
          )
          (lib.mkAfter # nu
            ''
              $env.ENV_CONVERSIONS = $env.ENV_CONVERSIONS?
                | default {}
                | merge {
                  NU_LIB_DIRS: {
                    from_string: {|s| $s | split row (char env_sep) | path expand --no-symlink }
                    to_string: {|v| $v | path expand --no-symlink | str join (char env_sep) }
                  }
                }
              def lsc [--all (-a) --short-names (-s) ...rest] {
                %ls --all=$all --short-names=$short_names ...($rest | default -e ['.']) | grid -ic
              }
            ''
          )
        ];
        plugins = [ pkgs.nushellPlugins.gstat ];
        settings = {
          show_banner = false;
          use_kitty_protocol = true;
        };
        shellAliases = {
          gs = "git status";
          lss = "ls -s";
        };
      };
    };
  };
}
