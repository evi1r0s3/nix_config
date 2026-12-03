{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    nmap
    rustscan
    socat
    metasploit
    sqlmap
    hashcat
    dirb
    gobuster
    hping
    aircrack-ng
    netdiscover
    john
    netcat
    ffuf
    tcpdump
    kismet
    binwalk
    can-utils
    cve-bin-tool
    inetutils #telnet
    ghidra-bin
    thc-hydra
    seclists
    android-tools
  ];
}
