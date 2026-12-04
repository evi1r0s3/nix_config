{ pkgs, ... }:
let
  wemeet-cursor = pkgs.symlinkJoin {
    name = "wemeet";
    paths = [ pkgs.wemeet ];
    buildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      for bin in $out/bin/*; do
        wrapProgram "$bin" \
          --unset QT_QPA_PLATFORMTHEME \
          --set XCURSOR_THEME BreezeX-RosePine-Linux \
          --set XCURSOR_SIZE 48 \
          --prefix XCURSOR_PATH : "${pkgs.rose-pine-cursor}/share/icons" \
          --prefix LD_LIBRARY_PATH : "${pkgs.xorg.libXcursor}/lib"
      done
      sed -i "s|^Exec=wemeet|Exec=$out/bin/wemeet|" $out/share/applications/wemeetapp.desktop
    '';
  };
in
{
  environment.systemPackages = [
    wemeet-cursor
  ];
}
