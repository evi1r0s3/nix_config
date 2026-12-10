#!/usr/bin/env bash
# =============================================================================
# udisk-ctl —— ashell 栏上 U 盘：打开 / 挂载 / 卸载 / 弹出
# 由 modules/thunar.nix 经 writeShellApplication 打包
# =============================================================================
set -euo pipefail

usb_rows() {
  lsblk -Jp -o NAME,LABEL,SIZE,TYPE,FSTYPE,MOUNTPOINT,TRAN,RM,HOTPLUG 2>/dev/null \
    | jq -r '
      def parts:
        if (.children | type) == "array" then .children[]
        else empty end;
      .blockdevices[]
      | select((.tran == "usb") or (.rm == true) or (.hotplug == true))
      | select(.type != "loop")
      | [parts, (select(.fstype != null and .fstype != "") | .)]
      | .[]
      | select(.type == "part" or (.fstype != null and .fstype != ""))
      | select(.fstype != "swap")
      | [
          .name,
          (if .label != null and .label != "" then .label else (.name | sub(".*/"; "")) end),
          (.size // ""),
          (.mountpoint // ""),
          (.fstype // "")
        ]
      | @tsv
    '
}

mounted_count() {
  local n=0 mp
  while IFS=$'\t' read -r _ _ _ mp _; do
    [[ -n "${mp:-}" ]] && n=$((n + 1))
  done < <(usb_rows || true)
  echo "$n"
}

present_count() {
  local n=0
  while IFS=$'\t' read -r _; do
    n=$((n + 1))
  done < <(usb_rows || true)
  echo "$n"
}

json_status() {
  local mounted present
  mounted="$(mounted_count)"
  present="$(present_count)"
  if (( mounted > 0 )); then
    printf '%s\n' "{\"text\":\"\",\"alt\":\"connected\",\"tooltip\":\"U 盘：已挂载 ${mounted} 个\\n点击：打开 / 卸载 / 弹出\"}"
  elif (( present > 0 )); then
    printf '%s\n' "{\"text\":\"\",\"alt\":\"present\",\"tooltip\":\"U 盘：已插入未挂载（${present} 个）\\n点击菜单可挂载或打开\"}"
  else
    printf '%s\n' "{\"text\":\"\",\"alt\":\"disconnected\",\"tooltip\":\"U 盘：未检测到可移动磁盘\\n插入后点击可挂载 / 打开\"}"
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
    sleep 2
  done
}

do_mount() {
  local dev="$1"
  udisksctl mount -b "$dev"
}

do_unmount() {
  local dev="$1"
  udisksctl unmount -b "$dev"
}

do_eject() {
  local dev="$1"
  local disk
  disk="$(lsblk -npo PKNAME "$dev" 2>/dev/null | head -n1 || true)"
  udisksctl unmount -b "$dev" 2>/dev/null || true
  if [[ -n "$disk" ]]; then
    udisksctl power-off -b "$disk" || udisksctl power-off -b "$dev"
  else
    udisksctl power-off -b "$dev"
  fi
}

do_open() {
  local mp="$1"
  if [[ -z "$mp" ]]; then
    notify-send "U 盘" "尚未挂载"
    return 1
  fi
  thunar "$mp" >/dev/null 2>&1 &
}

menu() {
  local lines="" dev label size mp choice action rest
  while IFS=$'\t' read -r dev label size mp _; do
    [[ -z "$dev" ]] && continue
    if [[ -n "$mp" ]]; then
      lines+="打开 · ${label}（${size}）${dev}"$'\n'
      lines+="卸载 · ${label}（${size}）${dev}"$'\n'
      lines+="弹出 · ${label}（${size}）${dev}"$'\n'
    else
      lines+="挂载 · ${label}（${size}）${dev}"$'\n'
      lines+="挂载并打开 · ${label}（${size}）${dev}"$'\n'
    fi
  done < <(usb_rows || true)

  if [[ -z "$lines" ]]; then
    notify-send "U 盘" "未检测到可移动磁盘"
    return 0
  fi

  choice="$(printf '%s' "$lines" | tofi --prompt-text "U 盘")" || true
  [[ -z "${choice:-}" ]] && return 0

  action="${choice%% · *}"
  rest="${choice#* · }"
  dev="${rest##* }"

  case "$action" in
    打开)
      mp="$(lsblk -npo MOUNTPOINT "$dev" | awk 'NF{print; exit}')"
      do_open "$mp"
      ;;
    挂载)
      do_mount "$dev"
      notify-send "U 盘" "已挂载 ${dev}"
      ;;
    挂载并打开)
      mp="$(do_mount "$dev" | sed -n 's/.*at \(.*\)$/\1/p' | tail -n1)"
      if [[ -z "$mp" ]]; then
        mp="$(lsblk -npo MOUNTPOINT "$dev" | awk 'NF{print; exit}')"
      fi
      notify-send "U 盘" "已挂载 ${dev}"
      do_open "$mp"
      ;;
    卸载)
      do_unmount "$dev"
      notify-send "U 盘" "已卸载 ${dev}"
      ;;
    弹出)
      do_eject "$dev"
      notify-send "U 盘" "已弹出 ${dev}"
      ;;
    *) ;;
  esac
}

usage() {
  cat <<EOF
用法: udisk-ctl <命令>
  menu     打开 / 挂载 / 卸载 / 弹出
  listen   供 ashell 显示
  json     当前状态 JSON
EOF
}

cmd="${1:-menu}"
case "$cmd" in
  menu) menu ;;
  listen) listen_status ;;
  json) json_status ;;
  -h|--help|help) usage ;;
  *)
    usage >&2
    exit 1
    ;;
esac
