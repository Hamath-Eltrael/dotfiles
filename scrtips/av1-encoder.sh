#!/usr/bin/env bash

SOURCE_DIR=""
OUTPUT_DIR=""

#Argumente verarbeiten
while [[ $# -gt 0 ]]; do
  case $1 in
    -i) SOURCE_DIR="$2"; shift 2 ;;
    -o) OUTPUT_DIR="$2"; shift 2 ;;
    *) echo "Unknown option: $1"; shift ;;
  esac
done

if [[ -z "$SOURCE_DIR" || -z "$OUTPUT_DIR" ]]; then
    echo "Quellver- oder Zielverzeichnis fehlt"
    exit 1
fi

while IFS= read -r -d '' INPUT_FILE; do

    RELATIVE_PATH="${INPUT_FILE#$SOURCE_DIR/}"
    OUTPUT_FILE="$OUTPUT_DIR/$RELATIVE_PATH"

    mkdir -p "$(dirname "$OUTPUT_FILE")"

    echo "----------------------------------------"
    echo "Quelle: $INPUT_FILE"
    echo "Ziel:   $OUTPUT_FILE"
    echo "----------------------------------------"

    if [[ -f "$OUTPUT_FILE" ]]; then
        echo "Existiert bereits, überspringe..."
        continue
    fi

    TMP_FILE="${OUTPUT_FILE}.tmp.mkv"

    ffmpeg -nostdin -y -i "$INPUT_FILE" \
        -map 0:V \
        -map 0:a \
        -map 0:s? \
        -c:s copy \
        -c:a libopus -b:a 192k -af "aformat=channel_layouts=7.1|5.1|stereo|mono" \
        -c:v libsvtav1 \
        -pix_fmt yuv420p10le \
        -crf 23 \
        -preset 6 \
        -svtav1-params "tune=0:enable-variance-boost=1:variance-boost-strength=2" \
        "$TMP_FILE"

    if [[ $? -eq 0 ]]; then
        mv -- "$TMP_FILE" "$OUTPUT_FILE"
        echo "Fertig: $OUTPUT_FILE"
    else
        rm -f "$TMP_FILE"
        echo "FEHLER: $INPUT_FILE"
    fi

done < <(find "$SOURCE_DIR" -type f -iname "*.mkv" -print0)

echo "Alle Dateien verarbeitet."
