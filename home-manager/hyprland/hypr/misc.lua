hl.config({
  ecosystem = {
    -- 关闭更新 Hyprland 到新版本时弹出的弹窗。
    no_update_news = true,
    -- 关闭每年弹出两次的鼓励捐赠的弹窗。
    no_donation_nag = true,
  },
})
-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

hl.config({
    misc = {
        force_default_wallpaper = 0,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = true, -- If true disables the random hyprland logo / anime girl background. :(
        -- 允许透明 hyprlock 透出下方窗口（全屏 cmatrix 动态背景）
        session_lock_xray       = true,
    },
})
