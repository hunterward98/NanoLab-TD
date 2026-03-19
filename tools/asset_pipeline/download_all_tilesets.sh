#!/usr/bin/env bash
# Download all 10 chapter tilesets from PixelLab and process into game tiles.
# Usage: bash tools/asset_pipeline/download_all_tilesets.sh

set -e
TILESETS_DIR="tools/asset_pipeline/tilesets"
mkdir -p "$TILESETS_DIR"

# Tileset IDs by chapter (from PixelLab create_topdown_tileset calls)
declare -A TILESET_IDS
TILESET_IDS[1]="6d781cf3-85c9-49ba-9c0d-61df52d4f5bf"
TILESET_IDS[2]="db7b75f6-8c19-4a0b-b47b-8aa467480962"
TILESET_IDS[3]="43fd11e6-aca2-4177-9f00-a2c7e1df3a55"
TILESET_IDS[4]="c4a7a4f6-d065-41a0-a3ee-49083f4bd739"
TILESET_IDS[5]="2133db9d-7207-414c-ac87-d29958d12a70"
TILESET_IDS[6]="c9d92cf5-0fa0-471b-a864-7eeea8a3ba06"
TILESET_IDS[7]="8c45377a-7409-4a5f-b852-455761da8f1b"
TILESET_IDS[8]="cb135232-6318-4d8e-a90a-26ec51bf5301"
TILESET_IDS[9]="62a827cb-5841-4b3f-b766-53881af6cc3f"
TILESET_IDS[10]="c76d79b7-11d0-4b09-836c-ef38b49e38fd"

BASE_URL="https://api.pixellab.ai/mcp/tilesets"

echo "=== Downloading PixelLab Tilesets ==="

for ch in $(seq 1 10); do
    id="${TILESET_IDS[$ch]}"
    if [ "$id" = "PENDING" ]; then
        echo "  Ch${ch}: SKIPPED (not yet generated)"
        continue
    fi

    meta="$TILESETS_DIR/ch${ch}_metadata.json"
    img="$TILESETS_DIR/ch${ch}_image.png"

    if [ -f "$meta" ] && [ -f "$img" ] && [ -s "$img" ]; then
        echo "  Ch${ch}: already downloaded"
        continue
    fi

    echo -n "  Ch${ch}: downloading... "
    if curl -sS --fail -L -o "$meta" "${BASE_URL}/${id}/metadata" 2>/dev/null && \
       curl -sS --fail -L -o "$img" "${BASE_URL}/${id}/image" 2>/dev/null; then
        if [ -s "$img" ]; then
            echo "OK ($(stat -c%s "$img") bytes)"
        else
            echo "FAILED (empty image)"
            rm -f "$meta" "$img"
        fi
    else
        echo "FAILED (HTTP error - tileset may still be generating)"
        rm -f "$meta" "$img"
    fi
done

echo ""
echo "=== Processing into game tiles ==="
python3 tools/asset_pipeline/download_tilesets.py --dir "$TILESETS_DIR"
