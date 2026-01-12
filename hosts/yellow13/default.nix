{ ... }:
{
  homebrew = {
    casks = [
      "1password"
      "nordvpn"
      "notion"
      "plex"
      "permute"
      "signal"
      "zoom"
      "loom"
    ];
  };

  imports = [
    ../common/core
    ../common/workstation
    ../common/developer
    ../common/personal.nix
  ];
}
