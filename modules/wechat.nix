{ pkgs, ... }:
let
  wechat-hidpi = pkgs.symlinkJoin {
    name = "wechat";
    paths = [ pkgs.wechat ];
    buildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/wechat \
        --set QT_FONT_DPI 144 \
        --set XCURSOR_THEME BreezeX-RosePine-Linux \
        --set XCURSOR_SIZE 48 \
        --prefix XCURSOR_PATH : "${pkgs.rose-pine-cursor}/share/icons" \
        --set QT_SCREEN_SCALE_FACTORS 1.5 \
        --set QT_AUTO_SCREEN_SCALE_FACTOR 0 \
        --set QT_QPA_PLATFORM xcb
      sed -i "s|Exec=.*|Exec=$out/bin/wechat|" $out/share/applications/wechat.desktop
    '';
  };
in
{
  environment.systemPackages = [
    wechat-hidpi
  ];
}
