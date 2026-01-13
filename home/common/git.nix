{
  lib,
  config,
  configVars,
  ...
}:
{
  programs.git = {
    enable = true;
    ignores = [
      ".DS_Store"
      ".direnv"
    ];

    settings = {
      init.defaultBranch = "main";
      alias = {
        sla = "log --oneline --decorate --graph --all";
        co = lib.concatStringsSep " " [
          "!f() {"
          "git show-ref |"
          "cut -d/ -f3- |"
          "fzf-tmux |"
          "sed 's/remotes\\/origin\\///' |"
          "sed 's/tags\\///';"
          "};"
          "git checkout $(f)"
        ];
      };

      "color \"diff\"" = {
        old = "red bold";
        new = "green italic";
      };
      "color \"status\"" = {
        added = "green italic";
        changed = "blue";
        untracked = "magenta";
        branch = "yellow bold";
        unmerged = "red bold";
      };

      push.default = "simple";
      pull.rebase = true;

      gpg.format = "ssh";
      "gpg \"ssh\"".program = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
      commit.gpgsign = true;

      user = {
        signingkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBRg9FKa03UuS/SPokIVQdfA7GMlHyjvTQRf6oPzAegY";
        name = "Hass Khalid";
      };
    };
    includes = [ { path = "~/.config/git/${configVars.hostname}.config"; } ];
  };

  xdg.configFile."git/${configVars.hostname}.config" = {
    source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/git/${configVars.hostname}.config";
  };
}
