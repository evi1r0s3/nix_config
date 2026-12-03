{ pkgs, ... }:
{
  environment.systemPackages = with pkgs.unstable; [
    openclaw
  ];
}
