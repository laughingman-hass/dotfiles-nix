{
  pkgs,
  config,
  configVars,
  ...
}:
let
  homePath = config.home.homeDirectory;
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
        strship init fish | source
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
      rebuild = "nh darwin switch";
      rebuild-home = "nh home switch";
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
}
