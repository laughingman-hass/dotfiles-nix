{
  config,
  configVars,
  pkgs,
  ...
}:
{
  nixpkgs.hostPlatform = configVars.system;
  nix.settings.experimental-features = "nix-command flakes";
  nix.settings.trusted-users = [
    "root"
    configVars.user
  ];
  homebrew.enable = true;

  system.primaryUser = configVars.user;

  programs.fish.enable = true;
  programs.zsh.enable = true;
  programs.bash.enable = true;

  environment.shells = with pkgs; [
    fish
    zsh
    bash
  ];

  environment.systemPackages = with pkgs; [
    nix
    nix-index
    git
    jujutsu
    just
    nh

    _1password-cli
  ];

  networking = {
    computerName = configVars.hostname;
    hostName = configVars.hostname;
    localHostName = configVars.hostname;
  };

  system.configurationRevision = config.rev or config.dirtyRev or null;
  system.stateVersion = 6;
}
