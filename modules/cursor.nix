{ nixpkgs-unstable, ... }:
let
  cursor-hidpi = nixpkgs-unstable.symlinkJoin {
    name = "code-cursor";
    paths = [
      nixpkgs-unstable.code-cursor
    ];
    buildInputs = [ nixpkgs-unstable.makeWrapper ];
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
    nixpkgs-unstable.cursor-cli
  ];
}
