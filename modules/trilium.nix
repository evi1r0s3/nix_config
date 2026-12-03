{ pkgs, ... }:
{
  environment.systemPackages = with pkgs.unstable; [
    trilium-desktop
  ];
}
