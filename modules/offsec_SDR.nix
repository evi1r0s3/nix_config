{ pkgs, user-name, nur-pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    (pkgs.urh.override { USRPSupport = true; })
    pkgs.hackrf
    pkgs.uhd
    pkgs.gnuradio
    nur-pkgs.repos.sikmir.gps-sdr-sim
  ];

  hardware.hackrf.enable = true;
  users.users.${user-name}.extraGroups = [ "plugdev" ];
}
