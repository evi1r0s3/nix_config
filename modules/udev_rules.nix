{ user-name, ... }:
{
  users.groups.adbusers = { };
  users.users.${user-name}.extraGroups = [ "adbusers" ];

  services.udev.extraRules = ''
    # ScreenPad 的 clickpad 节点会和主触摸板抢 BTN_LEFT；触摸屏仍可用
    ACTION=="add|change", KERNEL=="event*", ATTRS{name}=="ELAN9009:00 04F3:2F2A Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
    # UX8402ZE：ASUE1212 同时暴露 Mouse + Touchpad，且 udev 默认同一 LIBINPUT_DEVICE_GROUP。
    # 编在一组时 libinput 把 Mouse 上的实体键当成 clickpad 点击；没有触点（按触摸板下方左右键）会被丢掉，wev 也收不到。
    # 拆开后实体键是普通鼠标键，落在当前光标位置。
    ACTION=="add|change", KERNEL=="event*", ATTRS{name}=="ASUE1212:00 04F3:3233 Mouse", ENV{LIBINPUT_DEVICE_GROUP}="asue1212-buttons"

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
