{ pkgs, lib, ... }:
let
  udiskCtl = pkgs.writeShellApplication {
    name = "udisk-ctl";
    runtimeInputs = with pkgs; [
      coreutils
      jq
      tofi
      libnotify
      udisks2
      util-linux
      xfce.thunar
    ];
    text = builtins.readFile ../home-manager/hyprland/ashell/scripts/udisk-ctl.sh;
  };
in
{
  # Thunar 是 GTK3：Wayland 下跟合成器 scale（笔记本 eDP 为 1），GDK_SCALE 无效。
  # 用 prev.xfce.thunar 包装，避免 overlay 自引用。
  nixpkgs.overlays = [
    (final: prev: {
      xfce = prev.xfce // {
        thunar = prev.symlinkJoin {
          name = "thunar";
          paths = [ prev.xfce.thunar ];
          nativeBuildInputs = [ prev.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/thunar \
              --set GDK_BACKEND x11 \
              --set GDK_SCALE 2 \
              --set GDK_DPI_SCALE 0.875
          '';
        };
      };
    })
  ];

  programs.thunar = {
    enable = true;
    # 插件
    plugins = with pkgs; [
      # TODO：archive 功能暂时还有问题
      #xfce.thunar-archive-plugin
      #xfce.thunar-volman
      #xfce.thunar-media-tags-plugin
      thunar-archive-plugin
      thunar-volman
      thunar-media-tags-plugin
    ];
  };
  environment.systemPackages = [
    udiskCtl
    pkgs.kdePackages.ark
    pkgs.ffmpegthumbnailer
    pkgs.libgsf
    pkgs.gvfs
  ];

  services.udisks2.enable = true;
  # 因为未使用xfce4作为桌面环境，所以开启xfconf程序用于保存xfce配置选项
  programs.xfconf.enable = true;
  # thunar的额外功能，挂载和图片预览
  services.gvfs = {
    enable = true;
    package = lib.mkForce pkgs.gnome.gvfs;
  };
  services.tumbler.enable = true;
  services.davfs2.enable = true;
}
