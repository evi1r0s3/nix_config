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
