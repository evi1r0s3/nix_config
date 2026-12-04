# =============================================================================
# nvidia-prime-mode —— ashell 栏上 GpuMode / CLI 显卡模式切换入口
# 路径：home-manager/hyprland/ashell/scripts/
# 由 hosts/.../nvidia.nix 经 writeShellApplication 打包；构建时 @switch@
# 替换为 nvidia-prime-mode-switch 的 store 路径。
#
# 核心流程（换模式不必 nixos-rebuild）：
#   选模式 → sudo 调用 switch-to-configuration 切换已生成的系统配置
#         → 提示并可选立即重启（PRIME 必须重启后才真正生效）
#
# 命令：
#   status / listen / json / sync / offload / menu
# =============================================================================
set -euo pipefail

# 构建期替换为特权助手绝对路径（见 nvidia.nix 中的 primeSwitch）
SWITCH="@switch@"
# 当前系统 profile；base = sync，specialisation/offload = offload
BASE_PROFILE="/nix/var/nix/profiles/system"

# ---------- tofi 菜单文案：写清「会切换配置」+「必须重启」----------
LABEL_SYNC="独显直通 · 性能优先｜将切换系统配置，并需重启后生效（外接屏更稳，耗电高）"
LABEL_OFFLOAD="核显为主 · 续航优先｜将切换系统配置，并需重启后生效（独显休眠，重负载用 nvidia-offload）"
LABEL_STATUS="仅查看当前模式说明（不切换、不重启）"
LABEL_REBOOT="配置已切换：立即重启以生效"
LABEL_CANCEL="配置已切换：我稍后自己重启"

# 当前激活的是哪套配置：
#   - 存在 /etc/specialisation 且内容为 offload → offload
#   - 否则视为 base → sync
current_mode() {
  if [[ -f /etc/specialisation ]]; then
    local spec
    spec="$(tr -d '[:space:]' </etc/specialisation)"
    case "$spec" in
      offload) echo offload ;;
      *) echo "$spec" ;;
    esac
  else
    echo sync
  fi
}

# 给通知 / 菜单标题用的中文短名
mode_title() {
  case "$(current_mode)" in
    sync) echo "独显直通" ;;
    offload) echo "核显为主" ;;
    *) current_mode ;;
  esac
}

# CLI / Settings 按钮的 status_command 输出
print_status() {
  local mode
  mode="$(current_mode)"
  case "$mode" in
    sync)
      cat <<EOF
当前：独显直通（PRIME sync）
效果：NVIDIA 常开，性能更好、外接屏更稳，耗电更高。
切换方式：选菜单项会先切换 NixOS 配置（specialisation），再重启后才真正生效。
无需每次 nixos-rebuild；但换模式后一定要重启。
EOF
      ;;
    offload)
      cat <<EOF
当前：核显为主（PRIME offload）
效果：默认 Intel 核显省电；独显多数时候休眠。
需要独显：nvidia-offload <命令>
切换方式：选菜单项会先切换 NixOS 配置（specialisation），再重启后才真正生效。
无需每次 nixos-rebuild；但换模式后一定要重启。
EOF
      ;;
    *)
      echo "当前特殊化配置：$mode"
      ;;
  esac
}

# ashell listen JSON：
#   text 留空 → 栏上只显示图标
#   alt=connected（独显直通）/ disconnected（核显为主·独显休眠）→ 绿/红
#   tooltip → 悬停才显示模式说明
json_status() {
  local mode
  mode="$(current_mode)"
  case "$mode" in
    sync)
      printf '%s\n' "{\"text\":\"\",\"alt\":\"connected\",\"tooltip\":\"显卡：独显直通（PRIME sync）\\n效果：NVIDIA 常开，性能/外接屏更好，耗电高\\n点击菜单可切换；切换会改系统配置且需重启\"}"
      ;;
    offload)
      printf '%s\n' "{\"text\":\"\",\"alt\":\"disconnected\",\"tooltip\":\"显卡：核显为主（PRIME offload）\\n效果：独显休眠省电；重负载用 nvidia-offload\\n点击菜单可切换；切换会改系统配置且需重启\"}"
      ;;
    *)
      printf '%s\n' "{\"text\":\"\",\"alt\":\"disconnected\",\"tooltip\":\"显卡：未知特殊化配置（$mode）\\n点击打开菜单\"}"
      ;;
  esac
}

# ashell 要求 listen_cmd 长驻；仅在状态变化时再打一行 JSON，避免刷屏
listen_status() {
  local last=""
  while true; do
    local now
    now="$(json_status)"
    if [[ "$now" != "$last" ]]; then
      printf '%s\n' "$now"
      last="$now"
    fi
    sleep 5
  done
}

# 配置已经 switch 成功后：强提醒必须重启，并给出 tofi 确认
confirm_reboot() {
  local target_title="$1"
  local choice
  notify-send -u critical "显卡模式 · 需要重启" \
    "已切换到「${target_title}」的系统配置。\n现在必须重启，新的 PRIME 模式才会生效。\n（不是 rebuild；是切换已生成的配置 + 重启）"
  choice="$(
    printf '%s\n%s\n' "$LABEL_REBOOT" "$LABEL_CANCEL" \
      | tofi --prompt-text "「${target_title}」配置已切换 —— 尚未生效，请重启："
  )" || true
  if [[ "$choice" == "$LABEL_REBOOT" ]]; then
    systemctl reboot
  else
    notify-send -u critical "显卡模式 · 仍需重启" \
      "系统配置已切到「${target_title}」，但当前会话还是旧模式。\n请尽快重启，否则显卡模式不会变。"
  fi
}

# 真正执行：sync → base profile；offload → specialisation/offload
do_switch() {
  local target="$1"
  local cur target_title
  cur="$(current_mode)"
  case "$target" in
    sync) target_title="独显直通" ;;
    offload) target_title="核显为主" ;;
    *) target_title="$target" ;;
  esac

  if [[ "$cur" == "$target" ]]; then
    notify-send "显卡模式" "已经是「${target_title}」，无需切换配置，也不用重启。"
    return 0
  fi

  notify-send "显卡模式" "正在切换系统配置到「${target_title}」……\n完成后还需要重启才会生效。"

  case "$target" in
    sync)
      if [[ ! -x "$BASE_PROFILE/bin/switch-to-configuration" ]]; then
        echo "缺少系统 profile：$BASE_PROFILE" >&2
        exit 1
      fi
      sudo "$SWITCH" sync
      ;;
    offload)
      # specialisation 只在 rebuild 过含本配置的系统后才存在
      if [[ ! -x "$BASE_PROFILE/specialisation/offload/bin/switch-to-configuration" ]]; then
        echo "缺少 offload specialisation，请先 rebuild" >&2
        notify-send -u critical "显卡模式" "还没有 offload 配置。\n请先 nixos-rebuild 一次生成 specialisation，再来切换。"
        exit 1
      fi
      sudo "$SWITCH" offload
      ;;
    *)
      echo "未知模式：$target" >&2
      exit 1
      ;;
  esac

  confirm_reboot "$target_title"
}

# ashell / CLI 入口：tofi 选出模式或只看说明
menu() {
  local cur choice
  cur="$(mode_title)"
  choice="$(
    printf '%s\n%s\n%s\n' "$LABEL_SYNC" "$LABEL_OFFLOAD" "$LABEL_STATUS" \
      | tofi --prompt-text "显卡模式（当前：${cur}）｜选项会切换配置，并需重启"
  )" || true

  case "$choice" in
    "$LABEL_SYNC") do_switch sync ;;
    "$LABEL_OFFLOAD") do_switch offload ;;
    "$LABEL_STATUS") notify-send "显卡模式" "$(print_status)" ;;
    *) ;;
  esac
}

usage() {
  cat <<EOF
用法: nvidia-prime-mode <命令>

切换流程：切换 NixOS 配置（specialisation）→ 重启 → 新模式生效
不需要每次 nixos-rebuild；但换模式后一定要重启。

命令:
  status   查看当前模式与效果说明
  listen   供 ashell 显示
  sync     切换到独显直通配置，并提示重启
  offload  切换到核显为主配置，并提示重启
  menu     打开选择菜单

当前: $(mode_title) ($(current_mode))
EOF
}

cmd="${1:-menu}"
case "$cmd" in
  status) print_status ;;
  listen) listen_status ;;
  json) json_status ;;
  sync) do_switch sync ;;
  offload) do_switch offload ;;
  menu) menu ;;
  -h|--help|help) usage ;;
  *)
    usage >&2
    exit 1
    ;;
esac
