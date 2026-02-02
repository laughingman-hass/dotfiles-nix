{ config, configVars, ... }:
{
  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = "Hass Khalid";
        email = "me@razgriz.io";
      };

      ui = {
        default-command = "log";
        pager = ":builtin";
      };

      revsets = {
        log = "present(@) | ancestors(immutable_heads().., 10) | present(trunk())";
      };

      revet-aliases = {
        "immutable_heads()" = "all() & ~mine()";
      };

      git = {
        fetch = [
          "main"
          "glob:hass/*"
        ];
        push = "main";
      };

      signing = {
        key = "~/.ssh/signing.pub";
        behavior = "own";
        backend = "ssh";

        backends.ssh = {
          program = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
          allowed-signers = "~/.ssh/allowed_signers";
        };
      };
    };
  };

  xdg.configFile."jj/conf.d/signing.toml" = {
    source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/jujutsu/signing.toml";
    force = true;
  };
}
