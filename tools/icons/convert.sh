#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SOURCE="$SCRIPT_DIR/go2rtc-viewer-icon.svg"
OUTPUT="$SCRIPT_DIR/generated"

fail() {
    printf '%s\n' "Error: Icon conversion failed. Generated files may be incomplete." >&2
    exit 1
}

if [ ! -f "$SOURCE" ]; then
    printf 'Error: SVG source not found: %s\n' "$SOURCE" >&2
    exit 1
fi

if [ -z "${MAGICK_BIN:-}" ]; then
    if [ -x "$SCRIPT_DIR/imagemagick/magick" ]; then
        MAGICK_BIN="$SCRIPT_DIR/imagemagick/magick"
    elif [ -x "$SCRIPT_DIR/imagemagick/magick.exe" ]; then
        MAGICK_BIN="$SCRIPT_DIR/imagemagick/magick.exe"
    elif command -v magick >/dev/null 2>&1; then
        MAGICK_BIN=magick
    else
        printf '%s\n' "Error: Install ImageMagick 7, extract a compatible portable build into $SCRIPT_DIR/imagemagick, or set MAGICK_BIN." >&2
        exit 1
    fi
fi

"$MAGICK_BIN" -version || fail
mkdir -p "$OUTPUT" || fail

PNG="$OUTPUT/icon.png"
IOS_PNG="$OUTPUT/icon-ios.png"
# Git Bash does not translate paths embedded in ImageMagick format prefixes.
if command -v cygpath >/dev/null 2>&1; then
    PNG=$(cygpath -w "$PNG") || fail
    IOS_PNG=$(cygpath -w "$IOS_PNG") || fail
fi

"$MAGICK_BIN" -background none "$SOURCE" \
    -resize '1024x1024!' -depth 8 "PNG32:$PNG" || fail

"$MAGICK_BIN" "$PNG" -background black \
    -alpha remove -alpha off -depth 8 "PNG24:$IOS_PNG" || fail

printf 'Generated 1024x1024 PNG icons in "%s".\n' "$OUTPUT"
