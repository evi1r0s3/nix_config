{ pkgs, ... }:
{
  fonts = {
    packages = [
      ###
      # 25.05
      # vista-fonts-chs
      pkgs.nerd-fonts.intone-mono
      pkgs.nerd-fonts.jetbrains-mono
      pkgs.nerd-fonts.comic-shanns-mono
      # pkgs.vistafonts-chs
      pkgs.ubuntu-sans-mono
      pkgs.noto-fonts-cjk-sans
      pkgs.unifont
      pkgs.maple-mono.NF-CN
      pkgs.sarasa-gothic
      # emojione #
      # wps fonts #
      #pkgs-nur.repos.rewine.ttf-wps-fonts
      #pkgs-nur.repos.rewine.ttf-ms-win10
      #inputs.wpsFonts.packages.${pkgs-default.system}.default
    ];
    fontDir.enable = true;
    fontconfig = {
      enable = true;
      includeUserConf = true;
      # 抗模糊优化
      antialias = true;
      hinting = {
        enable = true;
        style = "medium";
        autohint = true;
      };
      subpixel = {
        lcdfilter = "default";
        rgba = "rgb";
      };
    };
    # /run/current-system/sw/share/X11/fonts/
  };
}

