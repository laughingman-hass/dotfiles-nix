{ ... }:
{
  homebrew = {
    casks = [
      "1password"
      "nordvpn"
      "notion"
    ];
  };

  imports = [
    ../common/core
    ../common/workstation
    ../common/developer
    ../common/personal.nix
  ];
}
