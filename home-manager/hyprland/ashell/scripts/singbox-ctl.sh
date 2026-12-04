# =============================================================================
# singbox-ctl —— ashell 栏上 SingBox 菜单 / CLI
# 路径：home-manager/hyprland/ashell/scripts/（由 modules/singbox.nix 打包）
#
# 依赖本机 clash_api：127.0.0.1:9090（见 singbox 生成的 config.json）
# 选择器出站 tag：使用节点
#
# 命令：status | listen | menu | start | stop | restart | switch
# =============================================================================
set -euo pipefail

API="http://127.0.0.1:9090"
# 出站选择器名称（与 singbox.nix 生成配置一致）
SELECTOR="使用节点"

LABEL_STATUS="查看状态（服务 + 当前节点）"
LABEL_START="启动 sing-box"
LABEL_STOP="停止 sing-box"
LABEL_RESTART="重启 sing-box"
LABEL_SWITCH="切换节点（Clash API）"

selector_url() {
  # 对选择器名做 URL 编码，避免中文路径失败
  local enc
  enc="$(printf '%s' "$SELECTOR" | jq -sRr @uri)"
  printf '%s/proxies/%s' "$API" "$enc"
}

service_active() {
  systemctl is-active --quiet singbox
}

current_node() {
  if ! service_active; then
    echo ""
    return 0
  fi
  curl -fsS -m 2 "$(selector_url)" 2>/dev/null | jq -r '.now // empty' || true
}

print_status() {
  if service_active; then
    local node
    node="$(current_node)"
    if [[ -n "$node" ]]; then
      cat <<EOF
服务：运行中（active）
当前节点：${node}
选择器：${SELECTOR}
API：${API}
EOF
    else
      cat <<EOF
服务：运行中（active）
当前节点：无法读取（API 无响应或选择器不存在）
选择器：${SELECTOR}
API：${API}
EOF
    fi
  else
    cat <<EOF
服务：已停止
当前节点：（无）
EOF
  fi
}

# ashell 栏上不显示 text（只留图标）；状态/节点写在 tooltip；alt 供配色与 icons/alert
json_status() {
  if service_active; then
    local node
    node="$(current_node)"
    if [[ -z "$node" ]]; then
      node="未知节点"
    fi
    printf '%s\n' "{\"text\":\"\",\"alt\":\"connected\",\"tooltip\":\"sing-box：运行中\\n当前节点：${node}\\n点击打开菜单：启停 / 重启 / 切节点\"}"
  else
    printf '%s\n' "{\"text\":\"\",\"alt\":\"disconnected\",\"tooltip\":\"sing-box：已停止\\n当前节点：（无）\\n点击打开菜单可启动\"}"
  fi
}

listen_status() {
  local last=""
  while true; do
    local now
    now="$(json_status)"
    if [[ "$now" != "$last" ]]; then
      printf '%s\n' "$now"
      last="$now"
    fi
    sleep 3
  done
}

do_start() {
  systemctl start singbox
  sleep 1
  notify-send "sing-box" "$(print_status)"
}

do_stop() {
  systemctl stop singbox
  notify-send "sing-box" "已停止"
}

do_restart() {
  systemctl restart singbox
  sleep 1
  notify-send "sing-box" "$(print_status)"
}

do_switch() {
  if ! service_active; then
    notify-send -u critical "sing-box" "服务未运行，无法切换节点。请先启动。"
    return 1
  fi

  local url now_node choice
  url="$(selector_url)"
  now_node="$(curl -fsS -m 3 "$url" | jq -r '.now')"

  # tofi 列出全部可选节点；标题里带上当前节点
  choice="$(
    curl -fsS -m 3 "$url" | jq -r '.all[]' \
      | tofi --prompt-text "切换节点（当前：${now_node}）"
  )" || true

  if [[ -z "${choice:-}" ]]; then
    return 0
  fi

  curl -fsS -m 5 -X PUT "$url" \
    -H 'Content-Type: application/json' \
    -d "$(jq -nc --arg n "$choice" '{name:$n}')" >/dev/null

  notify-send "sing-box" "已切换节点：\n${choice}"
}

menu() {
  local cur choice
  if service_active; then
    cur="$(current_node)"
    [[ -z "$cur" ]] && cur="运行中"
  else
    cur="已停止"
  fi

  choice="$(
    printf '%s\n%s\n%s\n%s\n%s\n' \
      "$LABEL_STATUS" "$LABEL_START" "$LABEL_STOP" "$LABEL_RESTART" "$LABEL_SWITCH" \
      | tofi --prompt-text "sing-box（当前：${cur}）"
  )" || true

  case "$choice" in
    "$LABEL_STATUS") notify-send "sing-box 状态" "$(print_status)" ;;
    "$LABEL_START") do_start ;;
    "$LABEL_STOP") do_stop ;;
    "$LABEL_RESTART") do_restart ;;
    "$LABEL_SWITCH") do_switch ;;
    *) ;;
  esac
}

usage() {
  cat <<EOF
用法: singbox-ctl <命令>

命令:
  status   显示服务与当前节点
  listen   ashell listen_cmd（JSON 流）
  menu     综合菜单（启停/重启/切节点）
  start | stop | restart | switch

当前:
$(print_status)
EOF
}

cmd="${1:-menu}"
case "$cmd" in
  status) print_status ;;
  listen) listen_status ;;
  json) json_status ;;
  menu) menu ;;
  start) do_start ;;
  stop) do_stop ;;
  restart) do_restart ;;
  switch) do_switch ;;
  -h|--help|help) usage ;;
  *)
    usage >&2
    exit 1
    ;;
esac
