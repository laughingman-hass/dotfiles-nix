{ lib, config, ... }:
{
  options.dotfilesPath = lib.mkOption {
    type = lib.types.str;
    default = "${config.home.homeDirectory}/code/dotfiles/nix/files";
  };

  config = {
    programs.fzf.enable = true;
  };

  imports = [
    ./base.nix
    ./fish.nix
    ./ssh.nix
  ];
}
