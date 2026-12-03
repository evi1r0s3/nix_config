{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    wemeet
  ];
}
