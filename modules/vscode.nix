{ nixpkgs-unstable, ... }:
let
  vscode-hidpi = nixpkgs-unstable.symlinkJoin {
    name = "vscode";
    paths = [
      nixpkgs-unstable.vscode
    ];
    buildInputs = [ nixpkgs-unstable.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/code \
        --add-flags "--force-device-scale-factor=1.75"
      sed -i "s|Exec=.*|Exec=$out/bin/code|" $out/share/applications/code.desktop
    '';
  };
in
{
  environment.systemPackages = with nixpkgs-unstable; [
    vscode-hidpi
  ];
}
