{ pkgs, ... }:
{
  environment.systemPackages = with pkgs.unstable; [
    opencloud-desktop
  ];
}
