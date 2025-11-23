{ configVars, ... }:
{

  config = {
    home.username = configVars.username;
    home.homeDirectory = "/Users/${configVars.username}";
    home.stateVersion = "25.05";
  };
}
