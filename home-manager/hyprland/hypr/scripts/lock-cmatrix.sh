# hyprlock + 全屏 cmatrix（Hyprland 0.57+：用 Lua dispatch，不用旧 [monitor;…] 语法）
set -euo pipefail

CLASS="hyprlock-cmatrix"

cleanup() {
  pkill -f "kitty --class=${CLASS}" 2>/dev/null || true
  pkill -x cmatrix 2>/dev/null || true
}
trap cleanup EXIT

for _ in $(seq 1 50); do
  if hyprctl monitors 2>/dev/null | grep -q '^Monitor '; then
    break
  fi
  sleep 0.1
done

mapfile -t mons < <(hyprctl monitors -j | jq -r '.[].name')
if ((${#mons[@]} == 0)); then
  mons=(eDP-1)
fi

spawn_on_monitor() {
  local mon="$1"
  local before addr

  before="$(hyprctl clients -j | jq -c --arg c "$CLASS" '[.[] | select(.class == $c) | .address]')"

  hyprctl dispatch "hl.dsp.focus({ monitor = \"${mon}\" })" >/dev/null || true

  # 不要 --start-as=fullscreen / float：由窗口规则 + 下面的 fullscreen dispatch 铺满
  kitty \
    --class="$CLASS" \
    --override background=#000000 \
    --override background_opacity=1.0 \
    --override confirm_os_window_close=0 \
    --override remember_window_size=no \
    -- cmatrix -ab -C blue &

  addr=""
  for _ in $(seq 1 40); do
    addr="$(
      hyprctl clients -j | jq -r --arg c "$CLASS" --argjson before "$before" '
        [.[] | select(.class == $c) | .address] as $now
        | ($now - $before)[0] // empty
      '
    )"
    if [[ -n "$addr" ]]; then
      break
    fi
    sleep 0.05
  done

  if [[ -n "$addr" ]]; then
    hyprctl dispatch "hl.dsp.window.move_to_monitor({ window = \"address:${addr}\", monitor = \"${mon}\" })" >/dev/null || true
    # float+fullscreen 会失效；只用真正的 fullscreen
    hyprctl dispatch "hl.dsp.window.fullscreen({ window = \"address:${addr}\", action = \"set\" })" >/dev/null || true
  fi
}

for mon in "${mons[@]}"; do
  spawn_on_monitor "$mon"
done

sleep 0.2
hyprlock
