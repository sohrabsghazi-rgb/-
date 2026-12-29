#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
PROJECT_DIR=$(cd -- "$SCRIPT_DIR/.." && pwd)
FRAMES_DIR=${FRAMES_DIR:-"$PROJECT_DIR/04_frames"}
FRAME_EXT=${FRAME_EXT:-exr}
AUDIO_IN_FILE=${AUDIO_IN_FILE:-"$PROJECT_DIR/05_audio/approved_mix.wav"}
OUT=${OUT:-"$PROJECT_DIR/06_master/hatif_shahr_20s_master_v1.mp4"}
AUDIO_IN=${AUDIO_IN:-0}

for cmd in ffmpeg ffprobe; do
  command -v "$cmd" >/dev/null 2>&1 || {
    echo "Missing required command: $cmd" >&2
    exit 1
  }
done

[[ -d "$FRAMES_DIR" ]] || {
  echo "Frames directory not found: $FRAMES_DIR" >&2
  exit 1
}

[[ -f "$AUDIO_IN_FILE" ]] || {
  echo "Approved audio not found: $AUDIO_IN_FILE" >&2
  exit 1
}

for ((i = 0; i < 480; i++)); do
  printf -v frame '%s/frame_%06d.%s' "$FRAMES_DIR" "$i" "$FRAME_EXT"
  [[ -f "$frame" ]] || {
    echo "Missing frame: $frame" >&2
    exit 1
  }
done

read -r width height < <(
  ffprobe -v error -select_streams v:0 \
    -show_entries stream=width,height -of csv=p=0:s=x \
    "$FRAMES_DIR/frame_000000.$FRAME_EXT" | head -n 1 | tr 'x' ' '
)

[[ "$width" == "3840" && "$height" == "2160" ]] || {
  echo "Expected native 3840x2160 frames, got ${width}x${height}" >&2
  exit 1
}

if ! ffprobe -v error -select_streams a:0 -show_entries stream=codec_type \
  -of csv=p=0 "$AUDIO_IN_FILE" | grep -q '^audio$'; then
  echo "No audio stream found: $AUDIO_IN_FILE" >&2
  exit 1
fi

mkdir -p "$(dirname -- "$OUT")"

ffmpeg -hide_banner -n \
  -framerate 24 -start_number 0 -i "$FRAMES_DIR/frame_%06d.$FRAME_EXT" \
  -i "$AUDIO_IN_FILE" \
  -map 0:v:0 -map 1:a:0 \
  -frames:v 480 -t 20 \
  -vf 'format=yuv420p10le' -r 24 -fps_mode cfr \
  -c:v libx265 -preset slow -crf 16 -maxrate 60M -bufsize 120M \
  -profile:v main10 -tag:v hvc1 \
  -color_primaries bt709 -color_trc bt709 -colorspace bt709 -color_range tv \
  -af "atrim=start=${AUDIO_IN}:duration=20,asetpts=PTS-STARTPTS" \
  -c:a aac -profile:a aac_low -b:a 320k -ar 48000 -ac 2 \
  -movflags +faststart \
  "$OUT"

printf 'Master written to: %s\n' "$OUT"
