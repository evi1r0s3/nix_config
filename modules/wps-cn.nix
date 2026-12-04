{ pkgs, ... }:
let
  wpsoffice-cn-hidpi = pkgs.symlinkJoin {
    name = "wps-office-cn";
    paths = [ pkgs.wpsoffice-cn ];
    buildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      for bin in $(ls $out/bin); do
        wrapProgram $out/bin/$bin \
          --set QT_FONT_DPI 144 \
          --set QT_QPA_PLATFORM xcb \
          --unset QT_QPA_PLATFORMTHEME \
          --set XCURSOR_THEME BreezeX-RosePine-Linux \
          --set XCURSOR_SIZE 48 \
          --prefix XCURSOR_PATH : "${pkgs.rose-pine-cursor}/share/icons" \
          --prefix LD_LIBRARY_PATH : "${pkgs.xorg.libXcursor}/lib" \
          --set QT_SCREEN_SCALE_FACTORS 1.5 \
          --set QT_AUTO_SCREEN_SCALE_FACTOR 0 \
          --set QT_IM_MODULE fcitx
      done
      for desktop in $(ls $out/share/applications); do
        sed -i "s|Exec=.*/bin/\(.*\)|Exec=$out/bin/\1|" $out/share/applications/$desktop
      done
    '';
  };
in
{
  environment.systemPackages = [
    wpsoffice-cn-hidpi
  ];
}
