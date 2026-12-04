{ pkgs, ... }:
{
  xresources.properties = {
    "Xcursor.theme" = "BreezeX-RosePine-Linux";
    "Xcursor.size" = 48;
    "Xft.dpi" = 144;
  };

  # 薄包装：逻辑在 ~/.config/hypr/scripts/，改脚本不必每次重编内容
  home.packages = [
    (pkgs.writeShellScriptBin "hyprlock-cmatrix" ''
      exec bash "$HOME/.config/hypr/scripts/lock-cmatrix.sh" "$@"
    '')
  ];

  home.file.".config/hypr" = {
    source = ./hypr;
    recursive = true;
  };

  home.file.".config/ashell" = {
    source = ./ashell;
    recursive = true;
    executable = true;
  };

  home.file.".config/tofi/config".source = ./tofi_config;
  home.file.".config/mako/config".source = ./mako_config;
}
