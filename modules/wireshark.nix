{ pkgs, user-name, ... }:
{
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };
  users.users.${user-name}.extraGroups = [ "wireshark" ];
}
