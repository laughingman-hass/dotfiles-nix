{ ... }:
{
  homebrew = {
    casks = [
      "1password"
      "nordvpn"
      "notion"
      "plex"
    ];
  };

  imports = [
    ../common/core
    ../common/workstation
    ../common/developer
    ../common/personal.nix
  ];
}
