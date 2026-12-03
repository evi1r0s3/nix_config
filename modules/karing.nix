{ pkgs, ... }:
{
    environment.systemPackages = with pkgs; [
        karing
    ];
}
