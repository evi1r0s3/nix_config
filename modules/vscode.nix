{ pkgs, ... }:
let
  vscode-hidpi = pkgs.unstable.symlinkJoin {
    name = "vscode";
    paths = [
      pkgs.unstable.vscode
    ];
    buildInputs = [ pkgs.unstable.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/code \
        --add-flags "--force-device-scale-factor=1.75"
      sed -i "s|Exec=.*|Exec=$out/bin/code|" $out/share/applications/code.desktop
    '';
  };
in
{
  environment.systemPackages = with pkgs.unstable; [
    vscode-hidpi
  ];
}
