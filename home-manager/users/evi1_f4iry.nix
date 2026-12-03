{ pkgs, lib, version, config, ... }:
{
    imports = [
        ../gtk-qt
        ../direnv
        ../fcitx5
        ../helix
        ../kitty
        #../ghostty
        ../Pictures
        ../shell
        ../zellij
        ../emacs
        ../hyprland
        # ../foot
    ];

    home = {
        username = "evi1_f4iry";
        homeDirectory = lib.mkForce "/home/evi1_f4iry";
        stateVersion = "${version}";
#        packages = with pkgs; [
#            wechat
#            (pkgs.symlinkJoin {
#                name = "wechat";
#                paths = [ pkgs.wechat ];
#                nativeBuildInputs = [ pkgs.makeWrapper ];
#                postBuild = ''
#                   wrapProgram $out/bin/wechat \
#                     --set QT_QPA_PLATFORM xcb \
#                     --set QT_SCALE_FACTOR 1.25 \
#                     --set QT_IM_MODULE fcitx \
#                     --set GTK_IM_MODULE fcitx \
#                     --set XMODIFIERS @im=fcitx 
#                '';
#            #})
#        ];
    };

    sops = {
        defaultSopsFile = ../../secrets/secrets.yaml;
        defaultSopsFormat = "yaml";
        age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
    };

    programs.home-manager.enable = true;

    sops.secrets = {
      "github/username" = { };  
      "github/email" = { };  
    };

    sops.templates."git-config" = {
        content = ''
            [user]
                name = ${config.sops.placeholder."github/username"}
                email = ${config.sops.placeholder."github/email"}
        '';
    };
    
    programs.git = {
        enable = true;
        settings = {
            init.defaultBranch = "main";
        };
        includes = [
            { path = config.sops.templates."git-config".path; }
        ];
    };
#    xdg.desktopEntries.wechat = {
#      name = "wechat";
#      exec = "${pkgs.coreutils}/bin/env GTK_IM_MODULE=fcitx ${pkgs.wechat}/bin/wechat %U";
#      icon = "wechat";
#      terminal = false;
#      categories = [ "Utility" ];
#    };
}
