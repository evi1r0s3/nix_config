# =============================================================================
# netbird-ctl —— ashell 栏上 NetBird 菜单 / CLI
# 路径：home-manager/hyprland/ashell/scripts/（由 modules/netbird.nix 打包）
#
# NetBird 是组网 mesh，没有 sing-box 那种「代理节点」；
# 「对等节点」指 peers；「强制重连」= down 后再 up。
#
# 命令：status | listen | menu | up | down | restart | reconnect | peers
# =============================================================================
set -euo pipefail

LABEL_STATUS="查看状态（连接 / IP / 对等数量）"
LABEL_UP="连接 NetBird（netbird up）"
LABEL_DOWN="断开 NetBird（netbird down）"
LABEL_RESTART="重启 netbird 服务"
LABEL_RECONNECT="强制重连（断开后再连接）"
LABEL_PEERS="查看 / 选择对等节点详情"

nb_json() {
  netbird status --json 2>/dev/null || echo '{}'
}

daemon_status() {
  nb_json | jq -r '.daemonStatus // "Unknown"'
}

print_status() {
  local j st ip fqdn peers_t peers_c mgmt
  j="$(nb_json)"
  st="$(jq -r '.daemonStatus // "Unknown"' <<<"$j")"
  ip="$(jq -r '.netbirdIp // "—"' <<<"$j")"
  fqdn="$(jq -r '.fqdn // "—"' <<<"$j")"
  peers_t="$(jq -r '.peers.total // 0' <<<"$j")"
  peers_c="$(jq -r '.peers.connected // 0' <<<"$j")"
  mgmt="$(jq -r 'if .management.connected then "管理端已连接" else "管理端未连接" end' <<<"$j")"
  cat <<EOF
守护状态：${st}
本机域名：${fqdn}
本机地址：${ip}
对等节点：已连接 ${peers_c} / 共 ${peers_t}
${mgmt}
EOF
}

# 栏上不显示 text；连接信息放 tooltip；alt=connected|disconnected 驱动图标色/alert
json_status() {
  local j st ip peers_c peers_t alt
  j="$(nb_json)"
  st="$(jq -r '.daemonStatus // "Unknown"' <<<"$j")"
  ip="$(jq -r '.netbirdIp // empty' <<<"$j" | cut -d/ -f1)"
  peers_c="$(jq -r '.peers.connected // 0' <<<"$j")"
  peers_t="$(jq -r '.peers.total // 0' <<<"$j")"

  case "$st" in
    Connected) alt="connected" ;;
    *) alt="disconnected" ;;
  esac

  printf '%s\n' "{\"text\":\"\",\"alt\":\"${alt}\",\"tooltip\":\"NetBird：${st}\\n本机 IP：${ip:-—}\\n对等节点：${peers_c}/${peers_t}\\n点击打开菜单\"}"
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
    sleep 5
  done
}

do_up() {
  netbird up
  sleep 1
  notify-send "NetBird" "$(print_status)"
}

do_down() {
  netbird down
  notify-send "NetBird" "已断开"
}

do_restart() {
  systemctl restart netbird
  sleep 2
  notify-send "NetBird" "$(print_status)"
}

do_reconnect() {
  notify-send "NetBird" "正在强制重连……"
  netbird down || true
  sleep 1
  netbird up
  sleep 1
  notify-send "NetBird" "$(print_status)"
}

# 列出 peers，选中后弹详细说明（不能像代理那样「切换出口」）
do_peers() {
  local j choice detail
  j="$(nb_json)"
  if [[ "$(jq -r '.peers.details // [] | length' <<<"$j")" -eq 0 ]]; then
    notify-send "NetBird" "当前没有对等节点信息（未连接或列表为空）"
    return 0
  fi

  choice="$(
    jq -r '.peers.details[] | "\(.fqdn // .netbirdIp)｜\(.status)｜\(.netbirdIp // "—")｜\(.connectionType // "-")"' <<<"$j" \
      | tofi --prompt-text "对等节点（查看详情，非切换代理）"
  )" || true

  if [[ -z "${choice:-}" ]]; then
    return 0
  fi

  local fqdn
  fqdn="$(cut -d'｜' -f1 <<<"$choice")"
  detail="$(
    jq -r --arg f "$fqdn" '
      .peers.details[]
      | select((.fqdn // "") == $f)
      | "域名：\(.fqdn // "—")\n地址：\(.netbirdIp // "—")\n状态：\(.status // "—")\n连接：\(.connectionType // "—")\n延迟：\(.latency // 0)"
    ' <<<"$j"
  )"
  notify-send "NetBird 对等节点" "$detail"
}

menu() {
  local cur choice
  cur="$(daemon_status)"
  choice="$(
    printf '%s\n%s\n%s\n%s\n%s\n%s\n' \
      "$LABEL_STATUS" "$LABEL_UP" "$LABEL_DOWN" "$LABEL_RESTART" "$LABEL_RECONNECT" "$LABEL_PEERS" \
      | tofi --prompt-text "NetBird（当前：${cur}）"
  )" || true

  case "$choice" in
    "$LABEL_STATUS") notify-send "NetBird 状态" "$(print_status)" ;;
    "$LABEL_UP") do_up ;;
    "$LABEL_DOWN") do_down ;;
    "$LABEL_RESTART") do_restart ;;
    "$LABEL_RECONNECT") do_reconnect ;;
    "$LABEL_PEERS") do_peers ;;
    *) ;;
  esac
}

usage() {
  cat <<EOF
用法: netbird-ctl <命令>

命令:
  status      连接状态摘要
  listen      ashell listen_cmd
  menu        综合菜单
  up|down|restart|reconnect|peers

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
  up) do_up ;;
  down) do_down ;;
  restart) do_restart ;;
  reconnect) do_reconnect ;;
  peers) do_peers ;;
  -h|--help|help) usage ;;
  *)
    usage >&2
    exit 1
    ;;
esac
