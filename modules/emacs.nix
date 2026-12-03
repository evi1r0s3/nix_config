{ pkgs, ... }:
{
  environment.systemPackages = with pkgs.unstable; [
    emacs30-nox
    emacs30-pgtk
  ];
}
