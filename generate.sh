#!/bin/bash

set -e

CONCAT_ONLY=false

# オプション解析
while [[ $# -gt 0 ]]; do
  case $1 in
    --concat-only)
      CONCAT_ONLY=true
      shift
      ;;
    -*)
      echo "Unknown option: $1"
      exit 1
      ;;
    *)
      SCENARIO="$1"
      shift
      ;;
  esac
done

if [ -z "$SCENARIO" ]; then
  echo "Usage: $0 <scenario-name> [--concat-only]"
  echo "Example: $0 hotel-washer"
  echo "         $0 hotel-washer --concat-only"
  exit 1
fi

SCENARIO_DIR="scenarios/$SCENARIO"
INDEX_FILE="$SCENARIO_DIR/index.txt"

if [ ! -d "$SCENARIO_DIR" ]; then
  echo "Error: Scenario directory not found: $SCENARIO_DIR"
  exit 1
fi

if [ ! -f "$INDEX_FILE" ]; then
  echo "Error: Index file not found: $INDEX_FILE"
  exit 1
fi

REGION="ap-northeast-1"
ENGINE="neural"
OUTDIR="output/$SCENARIO/audio"
FINAL="output/$SCENARIO/full.mp3"

if [ "$CONCAT_ONLY" = false ]; then
  mkdir -p "$OUTDIR"
  rm -f "$OUTDIR"/*.mp3 "output/$SCENARIO/concat.txt" "$FINAL"

  echo "▶ 音声生成開始: $SCENARIO"

  seq=0
  while IFS= read -r line || [ -n "$line" ]; do
    # コメントと空行をスキップ
    [[ "$line" =~ ^#.*$ || -z "$line" ]] && continue

    ssml_file=$(echo "$line" | awk '{print $1}')
    voice=$(echo "$line" | awk '{print $2}')

    if [ ! -f "$SCENARIO_DIR/$ssml_file" ]; then
      echo "Warning: SSML file not found: $SCENARIO_DIR/$ssml_file"
      continue
    fi

    mp3_file=$(printf "%03d_%s.mp3" "$seq" "${ssml_file%.ssml}")

    aws polly synthesize-speech \
      --region "$REGION" \
      --engine "$ENGINE" \
      --voice-id "$voice" \
      --text-type ssml \
      --text "file://$SCENARIO_DIR/$ssml_file" \
      --output-format mp3 \
      "$OUTDIR/$mp3_file" > /dev/null

    echo "生成: $mp3_file"
    seq=$((seq + 1))
  done < "$INDEX_FILE"
fi

echo "▶ 結合中..."

rm -f "output/$SCENARIO/concat.txt" "$FINAL"

for f in $(ls "$OUTDIR"/*.mp3 | sort); do
  echo "file 'audio/$(basename "$f")'" >> "output/$SCENARIO/concat.txt"
done

ffmpeg -y -loglevel error -f concat -safe 0 -i "output/$SCENARIO/concat.txt" -c copy "$FINAL"

echo "✅ 完成: $FINAL"
