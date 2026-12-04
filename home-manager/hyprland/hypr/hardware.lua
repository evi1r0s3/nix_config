-- nvidia
hl.config({
    opengl = { nvidia_anti_flicker = true },
})
-- 笔记本显示器
hl.monitor({
  output = "eDP-1",
  mode = "2880x1800@120.00100",
  position = "0x0",
  scale = 1,
})

hl.monitor({
  output = "DP-1",
  mode = "2880x864@120.01600",
  position = "auto-down",
  scale = 1,
})

-- 未知显示器的基础 fallback（会被下面逻辑覆盖）
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto-left",
  scale = 1,          -- 临时值，后面会改
})

-- 根据分辨率决定 scale 和 mode 的函数
local function configure_external_monitor(mon)
  -- 跳过已经明确配置的内置显示器
  if mon.name == "eDP-1" or mon.name == "DP-1" then
    return
  end

  local w = mon.width or (mon.mode and mon.mode.width) or 0
  local h = mon.height or (mon.mode and mon.mode.height) or 0
  if w == 0 or h == 0 then
    return
  end

  local scale
  local mode = "preferred"

  if w < 1921 or h < 1081 then
    -- 1080p 外接屏用 0.5，逻辑桌面更大、内容更舒适。Cursor 走 XWayland，避开 Wayland 分数缩放。
    mode = "highres"
    scale = 0.5
  elseif w < 2561 then
    scale = 1
  elseif w < 3841 then
    scale = 1.5
  else
    scale = 2
  end

  -- 重新应用配置（position 保持 auto-left，你也可以改成 "auto"）
  hl.monitor({
    output = mon.name,
    mode = mode,
    position = "auto-left",
    scale = scale,
  })
end

-- 监听新插入的显示器
hl.on("monitor.added", configure_external_monitor)

-- 启动时处理已经连接的显示器
for _, mon in ipairs(hl.get_monitors()) do
  configure_external_monitor(mon)
end
