{ pkgs, ... }:
let
  obsidian-hidpi = pkgs.unstable.symlinkJoin {
    name = "obsidian";
    paths = [
      pkgs.unstable.obsidian
    ];
    buildInputs = [ pkgs.unstable.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/obsidian \
        --unset NIXOS_OZONE_WL \
        --unset GDK_SCALE \
        --unset GDK_DPI_SCALE \
        --set ELECTRON_OZONE_PLATFORM_HINT x11 \
        --set ELECTRON_FORCE_DEVICE_SCALE_FACTOR 1.75 \
        --add-flags "--ozone-platform=x11" \
        --add-flags "--force-device-scale-factor=1.75"
      sed -i "s|^Exec=[^ ]*|Exec=$out/bin/obsidian|" $out/share/applications/*.desktop
    '';
  };
in
{
  environment.systemPackages = [
    obsidian-hidpi
    pkgs.unstable.pandoc
    pkgs.unstable.nodejs
  ];
}
