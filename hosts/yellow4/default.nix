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
    ../common/personal.nix
  ];
}
