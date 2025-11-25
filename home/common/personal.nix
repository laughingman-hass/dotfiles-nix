{ ... }:
{
  programs.git.includes = [
    { contents.user.email = "me@razgriz.io"; }
  ];

  programs.jujutsu.settings.user.email = "me@razgriz.io";
}
