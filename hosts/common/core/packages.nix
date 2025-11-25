{ pkgs, inputs, ... }:
{
  environment.systemPackages = with pkgs; [
    bat
    direnv
    eza
    fd
    fzf
    jq
    mise
    pam-reattach
    ripgrep
    starship
    tea
    tree
    tree-sitter
    zellij

    inputs.neovim-nightly-overlay.packages.${pkgs.system}.default
    lua51Packages.lua
    lua51Packages.luarocks
  ];
}
