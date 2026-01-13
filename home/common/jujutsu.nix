{ config, configVars, ... }:
{
  programs.jujutsu = {
    enable = true;
    settings = {
      user.name = "Hass Khalid";

      ui = {
        default-command = "log";
        pager = ":builtin";
      };

      revsets.log = "present(@) | ancestors(immutable_heads().., 10) | present(trunk())";
    };
  };

  xdg.configFile."jj/conf.d/signing.toml" = {
    source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/jujutsu/${configVars.hostname}.toml";
    force = true;
  };
}
