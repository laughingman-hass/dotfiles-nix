{
  lib,
  config,
  configVars,
  ...
}:
{
  options.dotfilesPath = lib.mkOption {
    type = lib.types.str;
    default = "${config.home.homeDirectory}/code/dotfiles/nix/files";
  };

  config = {
    programs.fzf.enable = true;
    programs.fzf.enableFishIntegration = true;

    xdg.configFile."amethyst/amethyst.yml" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/amethyst/amethyst.yml";
      force = true;
    };

    xdg.configFile."ghostty/config" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/ghostty/config";
      force = true;
    };

    xdg.configFile."mise/config.toml" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/mise/config.toml";
      force = true;
    };

    xdg.configFile."nvim" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/code/dotfiles/nvim";
      force = true;
    };

    xdg.configFile."raycast/latest.rayconfig" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/raycast/latest.rayconfig";
      force = true;
    };

    xdg.configFile."zellij/config.kdl" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/zellij/config.kdl";
      force = true;
    };

    xdg.configFile."zellij/layouts" = {
      source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/zellij/layouts";
      recursive = true;
      force = true;
    };
  };

  imports = [
    ./base.nix
    ./direnv.nix
    ./fish.nix
    ./git.nix
    ./jujutsu.nix
    ./ripgrep.nix
    ./ssh.nix
    ./starship.nix
  ];
}
