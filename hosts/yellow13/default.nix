{ ... }:
{
  homebrew = {
    casks = [
      "1password"
    ];
  };

  imports = [
    ../common/core
    ../common/workstation
    ../common/developer
    ../common/personal.nix
  ];
}
