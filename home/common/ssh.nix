{ config, configVars, ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    matchBlocks = {
      "*" = {
        forwardAgent = false;
        addKeysToAgent = "no";
        compression = false;
        serverAliveInterval = 0;
        serverAliveCountMax = 3;
        hashKnownHosts = false;
        userKnownHostsFile = "~/.ssh/known_hosts";
        controlMaster = "no";
        controlPath = "~/.ssh/master-%r@%n:%p";
        controlPersist = "no";
      };
    };

    extraConfig = ''
      IdentityAgent "~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
    '';

    includes = [
      "${configVars.hostname}.config"
    ];
  };

  home.file.".ssh/${configVars.hostname}.config" = {
    source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/ssh/${configVars.hostname}.config";
    force = true;
  };

  home.file.".ssh/${configVars.hostname}.config" = {
    source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/ssh/authorized_keys";
    force = true;
  };

  xdg.configFile."1Password/ssh/agent.toml" = {
    source = config.lib.file.mkOutOfStoreSymlink "${config.dotfilesPath}/1password/agent.toml";
    force = true;
  };
}
