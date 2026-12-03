{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    seadrive-gui
  ];
}
