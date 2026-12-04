{ pkgs, ... }:
{
  home.pointerCursor = {
    enable = true;
    package = pkgs.rose-pine-cursor;
    name = "BreezeX-RosePine-Linux";
    size = 48;
    gtk.enable = true;
    x11.enable = true;
  };

  gtk = {
    enable = true;
    theme.name = "Dracula";
    theme.package = pkgs.dracula-theme;
    iconTheme.name = "Papirus-Dark";
    iconTheme.package = pkgs.papirus-icon-theme;
    gtk3.extraConfig = {
      "gtk-application-prefer-dark-theme" = "1";
    };
    gtk4.extraConfig = {
      "gtk-application-prefer-dark-theme" = "1";
    };
  };
  qt = {
    enable = true;
    style = {
      name = "kvantum";
    };
  };
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      gtk-theme = "Dracula";
      color-scheme = "prefer-dark";
      cursor-theme = "BreezeX-RosePine-Linux";
      cursor-size = 48;
    };
  };

  home.packages = [
    pkgs.dracula-theme
    pkgs.kdePackages.qtstyleplugin-kvantum
    pkgs.kdePackages.qqc2-desktop-style  # Required for KDE Connect and QML apps
    pkgs.kdePackages.breeze  # Provides Breeze Dark color scheme
  ];
  
  xdg.configFile = {
    "Kvantum/kvantum.kvconfig".text = ''
      [General]
      theme=Dracula
    '';
    "Kvantum/Dracula".source = "${pkgs.dracula-theme}/share/Kvantum/Dracula";
  };
}
