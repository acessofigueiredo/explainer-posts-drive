#!/usr/bin/env bash
# analyze-narration.sh — Analisa um áudio ou roteiro de narração e calcula
# duração exata, contagem de frames (30 fps) e orçamento sugerido por bloco narrativo.
#
# Uso:
#   scripts/analyze-narration.sh narracao.mp3 [fps]
#   scripts/analyze-narration.sh narracao.txt [fps]
set -euo pipefail

INPUT="${1:?uso: analyze-narration.sh <arquivo_audio_ou_texto> [fps]}"
FPS="${2:-30}"

[[ -f "$INPUT" ]] || { echo "Erro: arquivo não encontrado: $INPUT" >&2; exit 1; }

EXT="${INPUT##*.}"
EXT_LOWER="$(printf '%s' "$EXT" | tr '[:upper:]' '[:lower:]')"

is_audio=0
case "$EXT_LOWER" in
  mp3|wav|m4a|ogg|oga|opus|aac|flac|webm|mp4) is_audio=1 ;;
esac

if [[ "$is_audio" -eq 1 ]]; then
  command -v ffprobe >/dev/null 2>&1 || {
    echo "Erro: 'ffprobe' (ffmpeg) não encontrado para inspecionar o áudio '$INPUT'." >&2
    exit 1
  }
  DURATION="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$INPUT" | head -1)"
  CODEC="$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of csv=p=0 "$INPUT" | head -1)"
  SAMPLE_RATE="$(ffprobe -v error -select_streams a:0 -show_entries stream=sample_rate -of csv=p=0 "$INPUT" | head -1)"
  CHANNELS="$(ffprobe -v error -select_streams a:0 -show_entries stream=channels -of csv=p=0 "$INPUT" | head -1)"

  python3 - "$INPUT" "$DURATION" "$FPS" "$CODEC" "$SAMPLE_RATE" "$CHANNELS" <<'PY'
import json, math, sys
path, dur_s, fps_s, codec, sr, ch = sys.argv[1:]
dur = float(dur_s)
fps = int(fps_s)
frames = math.ceil(dur * fps)
result = {
    "mode": "audio",
    "file": path,
    "codec": codec or "unknown",
    "sample_rate_hz": int(sr) if sr.isdigit() else None,
    "channels": int(ch) if ch.isdigit() else None,
    "duration_seconds": round(dur, 3),
    "fps": fps,
    "duration_in_frames": frames,
    "suggested_beats_seconds": {
        "problem_20pct": round(dur * 0.20, 2),
        "solution_15pct": round(dur * 0.15, 2),
        "how_45pct": round(dur * 0.45, 2),
        "payoff_cta_20pct": round(dur * 0.20, 2),
    },
}
print(json.dumps(result, indent=2, ensure_ascii=False))
PY
else
  python3 - "$INPUT" "$FPS" <<'PY'
import json, math, re, sys
path, fps_s = sys.argv[1:]
fps = int(fps_s)
with open(path, "r", encoding="utf-8") as f:
    text = f.read()
words = re.findall(r"\b[\wÀ-ÖØ-öø-ÿ'-]+\b", text)
word_count = len(words)
# Ritmo natural em português falado (~135 wpm = 2.25 palavras/seg) + respiro
dur_natural = round(word_count / 2.25 + 1.5, 2) if word_count else 0.0
dur_technical = round(word_count / 2.0 + 1.5, 2) if word_count else 0.0
result = {
    "mode": "text",
    "file": path,
    "word_count": word_count,
    "fps": fps,
    "estimated_duration_seconds_natural": dur_natural,
    "estimated_frames_natural": math.ceil(dur_natural * fps),
    "estimated_duration_seconds_technical": dur_technical,
    "estimated_frames_technical": math.ceil(dur_technical * fps),
    "suggested_beats_seconds": {
        "problem_20pct": round(dur_natural * 0.20, 2),
        "solution_15pct": round(dur_natural * 0.15, 2),
        "how_45pct": round(dur_natural * 0.45, 2),
        "payoff_cta_20pct": round(dur_natural * 0.20, 2),
    },
}
print(json.dumps(result, indent=2, ensure_ascii=False))
PY
fi
