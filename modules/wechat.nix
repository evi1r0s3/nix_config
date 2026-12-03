{ nixpkgs-default, ... }:
let
  wechat-hidpi = nixpkgs-default.symlinkJoin {
    name = "wechat";
    paths = [
      nixpkgs-default.wechat # need to build glibc
    ];
    buildInputs = [ nixpkgs-default.makeWrapper ];
    postBuild = ''
      #rm "$out/bin/wechat"
      wrapProgram $out/bin/wechat \
        --set QT_FONT_DPI 144 \
        --set XCURSOR_SIZE 48 \
        --set QT_SCREEN_SCALE_FACTORS 1.5 \
        --set QT_AUTO_SCREEN_SCALE_FACTOR 0 \
        --set QT_QPA_PLATFORM wayland \
        --set NIXOS_OZONE_WL 1 \
        --set QT_IM_MODULE text-input-unstable-v3
      sed -i "s|Exec=.*|Exec=$out/bin/wechat|" $out/share/applications/wechat.desktop
    '';
  };
in
{
  environment.systemPackages = [
    wechat-hidpi
  ];
}
#        --set QT_IM_MODULE fcitx \
#        --set SDL_IM_MODULE fcitx \
#        --set GTK_IM_MODULE fcitx \
#        --set GLFM_IM_MODULE fcitx \
#        --unset QT_QPA_PLATFORM \
#        --set XMODIFIERS "@im=fcitx"
# let
#   wechatLauncher = nixpkgs-default.writeShellScript "wechat-ime-launcher" ''
#     export QT_QPA_PLATFORM=xcb
#     export QT_IM_MODULE=ibus
#     export IBUS_USE_PORTAL=1
#     exec ${nixpkgs-default.wechat}/bin/wechat "$@"
#   '';
#   wechat = nixpkgs-default.symlinkJoin {
#     name = "wechat-with-fcitx-ibus";
#     paths = [ nixpkgs-default.wechat ];
#     postBuild = ''
#       rm "$out/bin/wechat"
#       cp ${wechatLauncher} "$out/bin/wechat"
#       rm "$out/share/applications/wechat.desktop"
#       substitute ${nixpkgs-default.wechat}/share/applications/wechat.desktop \
#         "$out/share/applications/wechat.desktop" \
#         --replace-fail "Exec=wechat " "Exec=$out/bin/wechat "
#     '';
#   };
#   in
# {  
#   environment.systemPackages = [
#     wechat
#   ];
# }
