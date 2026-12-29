#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
PROJECT_DIR=$(cd -- "$SCRIPT_DIR/.." && pwd)
MASTER=${1:-"$PROJECT_DIR/06_master/hatif_shahr_20s_master_v1.mp4"}
QA_DIR="$PROJECT_DIR/06_master/qa_frames"

for cmd in ffmpeg ffprobe; do
  command -v "$cmd" >/dev/null 2>&1 || {
    echo "Missing required command: $cmd" >&2
    exit 1
  }
done

[[ -f "$MASTER" ]] || {
  echo "Master not found: $MASTER" >&2
  exit 1
}

ffprobe -v error -count_frames \
  -show_entries 'stream=index,codec_type,codec_name,profile,width,height,pix_fmt,r_frame_rate,avg_frame_rate,nb_read_frames,color_range,color_space,color_transfer,color_primaries,sample_rate,channels,channel_layout,bit_rate:format=duration,size,bit_rate' \
  -of json "$MASTER"

ffmpeg -hide_banner -v error -xerror -i "$MASTER" -f null -

mkdir -p "$QA_DIR"
ffmpeg -hide_banner -n -i "$MASTER" \
  -vf "select='eq(n,0)+eq(n,72)+eq(n,168)+eq(n,240)+eq(n,288)+eq(n,384)+eq(n,479)'" \
  -fps_mode passthrough "$QA_DIR/f_%02d.png"

ffmpeg -hide_banner -i "$MASTER" \
  -af 'loudnorm=I=-14:TP=-1:LRA=11:print_format=json' -f null -

printf 'QA outputs written to: %s\n' "$QA_DIR"
