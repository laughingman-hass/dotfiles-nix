{ configVars, ... }:
{
  config = {
    home.username = configVars.user;
    home.homeDirectory = "/Users/${configVars.user}";
    home.stateVersion = "25.05";

    programs.home-manager.enable = true;
  };
}
