{ pkgs, ... }:
{
  environment.systemPackages = with pkgs.unstable; [
    claude-code
  ];
}
