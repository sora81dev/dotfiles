#!/usr/bin/env bash
set -euo pipefail

outdir="$HOME/Videos/Screenrecording"
logfile="${XDG_RUNTIME_DIR:-/tmp}/wf-recorder.log"

notify() {
  notify-send -a "Screen Recording" "$@"
}

if pgrep -x wf-recorder >/dev/null 2>&1; then
  pkill -INT -x wf-recorder || true
  for _ in $(seq 1 50); do
    pgrep -x wf-recorder >/dev/null 2>&1 || break
    sleep 0.1
  done
  notify "録画を停止しました"
  exit 0
fi

mkdir -p "$outdir"
file="$outdir/$(date +%Y-%m-%d_%H-%M-%S).mp4"

# Capture desktop audio from the current default sink monitor.
sink=""
if command -v pw-dump >/dev/null && command -v jq >/dev/null; then
  sink="$(
    pw-dump | jq -r '
      .[]
      | select(.type == "PipeWire:Interface:Metadata" and .props["metadata.name"] == "default")
      | .metadata[]
      | select(.key == "default.audio.sink")
      | .value.name
    ' | head -n 1
  )"
fi

if [[ -z "$sink" || "$sink" == "null" ]]; then
  notify -u critical "録画を開始できませんでした" "既定の出力デバイスが見つかりません"
  exit 1
fi

wf-recorder --audio="${sink}.monitor" -f "$file" >"$logfile" 2>&1 &
pid=$!
sleep 0.4
if ! kill -0 "$pid" 2>/dev/null; then
  notify -u critical "録画を開始できませんでした" "$logfile"
  exit 1
fi

notify "録画を開始しました" "$file"
