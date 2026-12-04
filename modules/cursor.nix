{ pkgs, ... }:
let
  cursor-hidpi = pkgs.unstable.symlinkJoin {
    name = "code-cursor";
    paths = [
      pkgs.unstable.code-cursor
    ];
    buildInputs = [ pkgs.unstable.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/cursor \
        --unset NIXOS_OZONE_WL \
        --unset GDK_SCALE \
        --unset GDK_DPI_SCALE \
        --set ELECTRON_OZONE_PLATFORM_HINT x11 \
        --set ELECTRON_FORCE_DEVICE_SCALE_FACTOR 1.75 \
        --add-flags "--ozone-platform=x11" \
        --add-flags "--force-device-scale-factor=1.75"
      sed -i "s|Exec=.*|Exec=$out/bin/cursor|" $out/share/applications/cursor.desktop
    '';
  };
in
{
  environment.systemPackages = [
    cursor-hidpi
    pkgs.unstable.cursor-cli
  ];
}
