{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    rose-pine-hyprcursor
    (sddm-astronaut.override {
      embeddedTheme = "hyptland_kath";
      themeConfig = {
        ScreenWidth = "2880";
        ScreenHeight = "1800";
        Font = "IntoneMono NFM";
        FontSize = "24";
      };
    })
  ];
  services.displayManager.sddm = {
    enable = true;
    enableHidpi = true;
    wayland.enable = true;
    theme = "sddm-astronaut-theme";
    settings.Theme.CursorTheme = "rose-pine-hyprcursor";
    extraPackages = with pkgs; [
      (sddm-astronaut.override {
        embeddedTheme = "hyptland_kath";
        themeConfig = {
          ScreenWidth = "2880";
          ScreenHeight = "1800";
          Font = "IntoneMono NFM";
          FontSize = "24";
        };
      })
    ];
  };
}
