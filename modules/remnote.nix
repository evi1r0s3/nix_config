{ pkgs, ... }:
let
  remnote-hidpi = pkgs.unstable.symlinkJoin {
    name = "remnote";
    paths = [
      pkgs.unstable.remnote
    ];
    buildInputs = [ pkgs.unstable.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/remnote \
        --add-flags "--force-device-scale-factor=1.75"
      sed -i "s|Exec=.*|Exec=$out/bin/remnote|" $out/share/applications/remnote.desktop
    '';
  };
in
{
  environment.systemPackages = with pkgs.unstable; [
    remnote-hidpi
  ];
}
