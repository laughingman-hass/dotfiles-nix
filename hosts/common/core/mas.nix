{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [ xcodes ];

  # homebrew = {
  #   masApps = {
  #     Lungo = 1263070803;
  #     Dropover = 1355679052;
  #   };
  # };
}
