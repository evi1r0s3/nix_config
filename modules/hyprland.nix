{ pkgs, lib, user-name, ... }:
let
  ashell-fix = pkgs.unstable.ashell.overrideAttrs (old: {
    buildInputs = old.buildInputs ++ [ pkgs.unstable.aws-lc ];
  });
in
{
  environment.systemPackages = [
    ashell-fix
    #
    pkgs.unstable.hyprpaper
    pkgs.unstable.hyprcursor
    #xorg.xrdb
    pkgs.unstable.xrdb
    pkgs.unstable.xdg-desktop-portal-hyprland
    #hyprland-qtutils
    pkgs.unstable.kdePackages.kwallet
    pkgs.unstable.kdePackages.polkit-kde-agent-1
    pkgs.unstable.rose-pine-hyprcursor
    pkgs.rose-pine-cursor
    pkgs.unstable.wev
    pkgs.unstable.wl-clipboard
    pkgs.unstable.cliphist
    pkgs.unstable.tofi
    pkgs.unstable.grim
    pkgs.unstable.swappy
    pkgs.unstable.wf-recorder
    pkgs.unstable.slurp
    pkgs.unstable.networkmanagerapplet
    pkgs.unstable.playerctl
    pkgs.unstable.cmatrix
    # for nvidia
    pkgs.unstable.egl-wayland
    pkgs.unstable.mako
    pkgs.unstable.libnotify
    pkgs.unstable.easyeffects
    #waybar
    # for eww
    #eww
    #pamixer
    pkgs.unstable.brightnessctl
    pkgs.unstable.bluetui
    pkgs.unstable.lm_sensors
  ];
  # bar
  services.upower.enable = true;
  # hyprland
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    withUWSM = true; # recommended for most users
    package = pkgs.unstable.hyprland;
  };
  # for x11 app supp
  services.xserver = {
    enable = true;
    xkb = {
      layout = "us";
      variant = "";
    };
  };
  ##### 方案 A：无 greetd / 无 DM；TTY1 自动登录 + UWSM 启 Hyprland，hyprlock 当登录墙
  services.xserver.autorun = false;
  services.xserver.displayManager.lightdm.enable = false;
  services.displayManager.gdm.enable = false;
  services.displayManager.sddm.enable = false;
  services.xserver.displayManager.startx.enable = false;
  systemd.defaultUnit = lib.mkForce "multi-user.target";
  systemd.services.display-manager.enable = false;

  # 仅 TTY1 自动登录；其余 TTY 正常登录，可作救援
  services.getty.autologinUser = lib.mkDefault null;
  systemd.services."getty@tty1" = {
    overrideStrategy = "asDropin";
    serviceConfig = {
      ExecStart = lib.mkForce [
        ""
        "${pkgs.unstable.util-linux}/bin/agetty --autologin ${user-name} --noclear --keep-baud tty1 115200,38400,9600 $TERM"
      ];
    };
  };

  services.logind.settings.Login = {
    NAutoVTs = 3;
  };

  # withUWSM=true 时不能用 start-hyprland，应走 uwsm start
  environment.loginShellInit = ''
    if [[ -z "$DISPLAY" ]] && [[ -z "$WAYLAND_DISPLAY" ]] && [[ "$(tty)" == "/dev/tty1" ]]; then
      exec uwsm start -e -D Hyprland hyprland.desktop
    fi
  '';
  programs.hyprlock.enable = true;
  #####
  

  # for keyring
  systemd = {
    user.services.polkit-gnome-authentication-agent-1 = {
      description = "polkit-gnome-authentication-agent-1";
      wantedBy = [ "graphical-session.target" ];
      wants = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.unstable.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
        Restart = "on-failure";
        RestartSec = 1;
        TimeoutStopSec = 10;
      };
    };
  };
}
