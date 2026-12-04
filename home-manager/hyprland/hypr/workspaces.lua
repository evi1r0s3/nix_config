local VAR = require("var")
-- 工作区
hl.workspace_rule({ workspace = "1", monitor = "eDP-1", default = true })
hl.workspace_rule({ workspace = "2", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "3", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "4", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "5", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "6", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "7", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "8", monitor = "eDP-1" })
-- 下屏幕
hl.workspace_rule({ workspace = "10", monitor = "DP-1", default = true })
-- 扩展屏
hl.workspace_rule({ workspace = "9", monitor = "", default = true })
-- 特殊工作区
hl.workspace_rule({ workspace = "special:magic" })

-- 替代已废弃的 on_created_empty（原 ws10 的 [f2] 按 fullscreen state 2 处理）
local empty_spawn = {
  ["10"] = { cmd = VAR.TERMINAL, fullscreen = true },
  ["9"] = { cmd = VAR.TERMINAL },
  ["special:magic"] = { cmd = VAR.TERMINAL },
}

hl.on("workspace.created", function(ws)
  if not ws or not ws.is_empty then
    return
  end
  local entry = empty_spawn[ws.name]
  if not entry then
    return
  end
  local rules = { workspace = ws.name .. " silent" }
  if entry.fullscreen then
    rules.fullscreen = true
  end
  hl.exec_cmd(entry.cmd, rules)
end)
