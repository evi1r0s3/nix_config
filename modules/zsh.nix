{ pkgs, ... }:
{
  users.defaultUserShell = pkgs.zsh;
  environment.systemPackages = with pkgs; [
    lsd
    atuin
    starship
  ];

  programs.zsh = {
    enable = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    histSize = 10000;
  };
}
