{ pkgs, ... }:
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.waylandFrontend = true;
    fcitx5.addons = with pkgs; [
      fcitx5-gtk
      qt6Packages.fcitx5-chinese-addons
      kdePackages.fcitx5-qt
    ];
  };
  # 无桌面管理器时仍要跑 XDG autostart，否则 fcitx5 不会起来
  services.xserver.desktopManager.runXdgAutostartIfNone = true;
}
