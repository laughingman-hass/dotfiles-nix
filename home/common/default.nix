{ configVars, ... }:
{

  config = {
    home.username = configVars.user;
    home.homeDirectory = "/Users/${configVars.user}";
    home.stateVersion = "25.05";
  };
}
