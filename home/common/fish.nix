{
  pkgs,
  config,
  configVars,
  ...
}:
let
  homePath = config.home.homeDirectory;

  catppuccin = pkgs.fetchFromGitHub {
    owner = "catppuccin";
    repo = "fish";
    rev = "main";
    sha256 = "sha256-Oc0emnIUI4LV7QJLs4B2/FQtCFewRFVp7EDv8GawFsA=";
  };
in
{
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set -U fish_greeting
      ulimit -n unlimited

        set --export NH_FLAKE ${homePath}/code/dotfiles/nix
        set --export CDPATH . $HOME $HOME/code $HOME/.config
        set --export EDITOR nvim
        set --export VISUAL nvim

      # nix store path
      if test -d /run/current-system/sw/bin
        fish_add_path /run/current-system/sw/bin
      end

      # shell prompt
      if type -q starship
        starship init fish | source
      end

      # direnv
      if type -q direnv
        direnv hook fish | source
      end

      # mise
      if type -q mise
        mise activate fish | source
      end

      # programming languages
      ## golang
      set --export GO111MODULE on
    '';
    shellAliases = {
      ssh = "TERM=xterm-256color command ssh";
      resystem = "nh darwin switch";
      rehome = "nh home switch";
    };
    plugins = [
      {
        name = "autopair";
        src = pkgs.fishPlugins.autopair.src;
      }
      {
        name = "colored-man-pages";
        src = pkgs.fishPlugins.colored-man-pages.src;
      }
    ];
  };

  xdg.configFile."fish/conf.d/keybinding.fish" = {
    source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/fish/keybinding.fish";
    force = true;
  };

  xdg.configFile."fish/conf.d/fzf.fish" = {
    source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/fish/fzf.fish";
    force = true;
  };

  xdg.configFile."fish/conf.d/local.fish" = {
    source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/fish/${configVars.hostname}.fish";
    force = true;
  };

  xdg.configFile."fish/themes" = {
    source = catppuccin + "/themes";
    recursive = true;
    force = true;
  };
}
