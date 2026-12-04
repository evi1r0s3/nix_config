--
hl.window_rule({ match = { class = ".*"}, suppress_event = "maximize" })
hl.window_rule({ match = { class = ".*"}, opacity = "0.95 override" })
-- XWayland 主窗口沿用全局圆角/透明/边框。
-- 弹出菜单（自带阴影）再套合成器边框会漏壁纸：关掉边框、圆角、模糊、阴影，并强制不透明。
local function xwayland_popup(name, match)
  hl.window_rule({
    name = name,
    match = match,
    opacity = "1.0 override",
    opaque = true,
    no_blur = true,
    no_shadow = true,
    rounding = 0,
    border_size = 0,
    decorate = false,
  })
end
xwayland_popup("xwayland-popup-empty-class", {
  xwayland = true,
  float = true,
  class = "^$",
})
xwayland_popup("xwayland-popup-empty-title", {
  xwayland = true,
  float = true,
  title = "^$",
})
xwayland_popup("wechat-popups", {
  xwayland = true,
  float = true,
  title = "negative:^(微信)$",
  class = "^(wechat|WeChat|weixin)",
})
--
hl.window_rule({ match = { class = "^(org.kde.polkit-kde-authentication-agent-1)$"}, float = true })
hl.window_rule({ match = { class = "^(nm-connection-editor)$"}, float = true })
hl.window_rule({ match = { class = "^(blueman-manager)$"}, float = true })

hl.window_rule({ match = { class = "^(wlogout)$"}, float = true })
-- hyprlock 底下的 cmatrix：真全屏（勿与 float 同开，否则会停在默认小窗）
hl.window_rule({
  match = { class = "^(hyprlock-cmatrix)$" },
  fullscreen = true,
  opacity = "1.0 override",
  opaque = true,
  no_blur = true,
  no_shadow = true,
  no_anim = true,
  border_size = 0,
  rounding = 0,
})
-- thunar
hl.window_rule({ match = { title = "^(thunar)$"}, float = true, size = {"(monitor_w*0.7)", "(monitor_h*0.5)"}, center = true })
-- nmtui
hl.window_rule({ match = { title = "^(nmtui)$"}, float = true, size = {"(monitor_w*0.7)", "(monitor_h*0.5)"}, center = true })
--
hl.window_rule({ match = { title = "^(打开)$"}, center = true })
-- magic workspace
hl.window_rule({ match = { workspace = "special:magic"}, float = true, size = {"(monitor_w*0.65)", "(monitor_h*0.35)"}, center = true })
-- wechat
hl.window_rule({ match = { title = "^(微信)$"}, float = true, center = true, size = {"(monitor_w*0.55)", "(monitor_h*0.75)"} })
-- wemeet 主窗口沿用全局装饰；弹出层走上面的 xwayland-popup 规则

-- Fix some dragging issues with XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})
