{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    nix
    nix-index
    git
    jujutsu
    just
    nh
  ];
}
