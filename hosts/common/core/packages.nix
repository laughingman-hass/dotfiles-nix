{ pkgs, inputs, ... }:
{
  environment.systemPackages = with pkgs; [
    bat
    direnv
    eza
    fd
    fzf
    jq
    pam-reattach
    ripgrep
    starship
    tea
    tree
    tree-sitter
    zellij

    slidev-cli
    devenv

    inputs.fenix.packages.${pkgs.system}.latest.toolchain

    inputs.neovim-nightly-overlay.packages.${pkgs.system}.default
    lua51Packages.lua
    lua51Packages.luarocks
  ];
}
