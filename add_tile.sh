#!/bin/bash
ATLAS=$1
ICON=$2
COL=$3
ROW=$4
TILE_SIZE=$5
OUTPUT=$6

OFFSET_X=$((COL * TILE_SIZE))
OFFSET_Y=$((ROW * TILE_SIZE))
X2=$(( OFFSET_X + TILE_SIZE - 1 ))
Y2=$(( OFFSET_Y + TILE_SIZE - 1 ))

convert "$ATLAS" -colorspace sRGB \
    \( "$ICON" -resize "${TILE_SIZE}x${TILE_SIZE}" \) \
    -geometry "+${OFFSET_X}+${OFFSET_Y}" -composite \
    "$OUTPUT"
