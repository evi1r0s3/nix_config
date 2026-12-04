-- Hyprland 会把「按下但没收到抬起」的鼠标键记成一直按着，客户端（含 wev）收不到
-- 后续点击，直到再按几次左键对上状态。ASUE1212 开机/hyprlock 容易留下这种残留。
-- 开关一次设备会清掉残留（https://github.com/hyprwm/Hyprland/discussions/15423）。
local function bounce_asue_pointer()
  local names = {
    "asue1212:00-04f3:3233-mouse",
    "asue1212:00-04f3:3233-touchpad",
  }
  for _, name in ipairs(names) do
    hl.device({ name = name, enabled = false })
  end
  hl.timer(function()
    for _, name in ipairs(names) do
      hl.device({ name = name, enabled = true })
    end
  end, { timeout = 300, type = "oneshot" })
end

hl.on("hyprland.start", function()
  hl.exec_cmd("hyprlock-cmatrix")
  hl.exec_cmd("brightnessctl -d asus")
  -- 通知
  hl.exec_cmd("mako")
  hl.exec_cmd("notify-send -u normal")
  -- 控制栏
  -- hl.exec_cmd("eww daemon")
  -- hl.exec_cmd("eww open main")
  -- hl.exec_cmd("waybar")
  hl.exec_cmd("ashell")
  -- 剪贴板
  hl.exec_cmd("wl-paste --type text --watch cliphist store --Stores only text data")
  hl.exec_cmd("wl-paste --type image --watch cliphist store --Stores only image data")
  -- 输入法
  hl.exec_cmd("fcitx5 -d --replace --enable dbusfrontend,fcitx4frontend,ibusfrontend")
  hl.exec_cmd("fcitx5-remote -r")
  -- hl.exec_cmd('echo "Xft.dpi: 172" | xrdb -merge')
  hl.exec_cmd('xrdb ~/.Xresources')
  -- 托盘
  hl.exec_cmd("nm-applet")
  -- 钥匙包，必须为钥匙包配置密码为空，否则每次都需要输入钥匙包密码，必须使用钥匙包否则每次都会要求wifi等其他需要保存的密码
  hl.exec_cmd("kwalletd6")
  -- 壁纸
  hl.exec_cmd("hyprpaper")
  -- flatpak，为flatpak安装的软件包调节必要的权限和缩放
  hl.exec_cmd("flatpak override --user --env=QT_SCREEN_SCALE_FACTORS=1.8 --env=XCURSOR_SIZE=24 --filesystem=xdg-download:rw com.dingtalk.DingTalk")
  hl.timer(bounce_asue_pointer, { timeout = 2000, type = "oneshot" })
end)

local bounced_after_focus = false
hl.on("window.active", function()
  if bounced_after_focus then
    return
  end
  bounced_after_focus = true
  bounce_asue_pointer()
end)
