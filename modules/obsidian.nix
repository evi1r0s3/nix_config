{ pkgs, ... }:
#let
#  obsidian-hidpi = pkgs.unstable.symlinkJoin {
#    name = "obsidian";
#    paths = [
#      pkgs.unstable.obsidian # need to build glibc
#    ];
#    buildInputs = [ pkgs.unstable.makeWrapper ];
#    postBuild = ''
#      wrapProgram $out/bin/obsidian \
#        --add-flags "--force-device-scale-factor=1.75"
#      sed -i "s|Exec=.*|Exec=$out/bin/obsidian|" $out/share/applications/obsidian.desktop
#    '';
#  };
#in
{
  environment.systemPackages = with pkgs.unstable; [
    #obsidian-hidpi
    obsidian
    # 用于导出类的插件
    pandoc
    # 用于github copliot接入插件
    nodejs
  ];
}
