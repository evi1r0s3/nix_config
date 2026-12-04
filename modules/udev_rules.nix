{ user-name, ... }:
{
  users.groups.adbusers = { };
  users.users.${user-name}.extraGroups = [ "adbusers" ];

  services.udev.extraRules = ''
    # Google
    SUBSYSTEM=="usb", ATTR{idVendor}=="18d1", MODE="0660", GROUP="adbusers", TAG+="uaccess"
    SUBSYSTEM=="usb", ATTR{idVendor}=="18d1", ATTR{idProduct}=="4e26", SYMLINK+="android_adb"
    SUBSYSTEM=="usb", ATTR{idVendor}=="18d1", ATTR{idProduct}=="4e26", SYMLINK+="android_fastboot"
    # Xiaomi (2717)
    SUBSYSTEM=="usb", ATTR{idVendor}=="2717", MODE="0660", GROUP="adbusers", TAG+="uaccess"
    SUBSYSTEM=="usb", ATTR{idVendor}=="2717", ATTR{idProduct}=="ff08", SYMLINK+="android_adb"
    SUBSYSTEM=="usb", ATTR{idVendor}=="2717", ATTR{idProduct}=="ff08", SYMLINK+="android_fastboot"
    # Telit / other (1bc7)
    SUBSYSTEM=="usb", ATTR{idVendor}=="1bc7", MODE="0660", GROUP="adbusers", TAG+="uaccess"
    SUBSYSTEM=="usb", ATTR{idVendor}=="1bc7", ATTR{idProduct}=="0100", SYMLINK+="android_adb"
    SUBSYSTEM=="usb", ATTR{idVendor}=="1bc7", ATTR{idProduct}=="0100", SYMLINK+="android_fastboot"
  '';
}
