self:
{ config, lib, pkgs, riglib, ... }:
let
  cfg = config.shell;
in
{
  options.shell = {
    zoxide.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable zoxide and its Fish shell integration.";
    };

    bat.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable bat, a syntax-highlighting cat replacement.";
    };

    fzf.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable fzf and its Fish key bindings.";
    };
  };

  config.riglets.shell = {
    tools =
      lib.optionals cfg.zoxide.enable [ pkgs.zoxide ]
      ++ lib.optionals cfg.bat.enable [ pkgs.bat ]
      ++ lib.optionals cfg.fzf.enable [ pkgs.fzf ];

    configFiles = riglib.writeFileTree (
      lib.optionalAttrs cfg.zoxide.enable {
        fish.conf.d."zoxide.fish" = ''
          # Make the z and zi commands available in interactive Fish shells.
          zoxide init fish | source
        '';
      }
      // lib.optionalAttrs cfg.fzf.enable {
        fish.conf.d."fzf.fish" = ''
          # Enable fzf's Fish key bindings and completion.
          fzf --fish | source
        '';
      }
    );

    meta = {
      description = "Composable interactive shell tools: zoxide, bat and fzf";
      intent = "toolbox";
      disclosure = "lazy";
      status = "stable";
      version = "0.1.0";
      whenToUse = [
        "Improving interactive directory navigation with zoxide"
        "Viewing files with bat"
        "Fuzzy-finding files, history and other selections with fzf"
      ];
      keywords = [ "shell" "zoxide" "z" "bat" "fzf" "fish" "bash" "zsh" ];
    };

    docs = ./docs;
  };
}
