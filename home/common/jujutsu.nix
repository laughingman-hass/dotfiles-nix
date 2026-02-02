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

      revsets = {
        log = "present(@) | ancestors(immutable_heads().., 10) | present(trunk())";
      };

      signing = {
        key = "~/.ssh/signing-key.pub";
        behavior = "own";
        backend = "ssh";

        backends.ssh = {
          program = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
          allowed-signers = "~/.ssh/allowed_signers";
        };
      };
    };
  };

  xdg.configFile."jj/conf.d/${configVars.hostname}.toml" = {
    source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/jujutsu/${configVars.hostname}.toml";
    force = true;
  };
}
