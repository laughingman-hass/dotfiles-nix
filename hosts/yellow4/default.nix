{ ... }:
{
  homebrew = {
    casks = [
      "1password"
      "nordvpn"
    ];
  };

  imports = [
    ../common/core
    ../common/workstation
    ../common/developer
    ../common/personal.nix
  ];
}
