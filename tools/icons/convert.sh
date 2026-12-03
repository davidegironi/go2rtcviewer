#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SOURCE="$SCRIPT_DIR/go2rtc-viewer-icon.svg"
OUTPUT="$SCRIPT_DIR/generated"
WEB="$SCRIPT_DIR/../../web"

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
mkdir -p "$WEB/icons" || fail

PNG="$OUTPUT/icon.png"
IOS_PNG="$OUTPUT/icon-ios.png"
FAVICON="$WEB/favicon.png"
ICON_192="$WEB/icons/Icon-192.png"
MASKABLE_192="$WEB/icons/Icon-maskable-192.png"
ICON_512="$WEB/icons/Icon-512.png"
MASKABLE_512="$WEB/icons/Icon-maskable-512.png"
# Git Bash does not translate paths embedded in ImageMagick format prefixes.
if command -v cygpath >/dev/null 2>&1; then
    PNG=$(cygpath -w "$PNG") || fail
    IOS_PNG=$(cygpath -w "$IOS_PNG") || fail
    FAVICON=$(cygpath -w "$FAVICON") || fail
    ICON_192=$(cygpath -w "$ICON_192") || fail
    MASKABLE_192=$(cygpath -w "$MASKABLE_192") || fail
    ICON_512=$(cygpath -w "$ICON_512") || fail
    MASKABLE_512=$(cygpath -w "$MASKABLE_512") || fail
fi

"$MAGICK_BIN" -background none "$SOURCE" \
    -resize '1024x1024!' -depth 8 "PNG32:$PNG" || fail

"$MAGICK_BIN" "$PNG" -background black \
    -alpha remove -alpha off -depth 8 "PNG24:$IOS_PNG" || fail

"$MAGICK_BIN" "$PNG" -resize '64x64!' -depth 8 "PNG32:$FAVICON" || fail
"$MAGICK_BIN" "$PNG" -resize '192x192!' -depth 8 "PNG32:$ICON_192" || fail
cp "$ICON_192" "$MASKABLE_192" || fail
"$MAGICK_BIN" "$PNG" -resize '512x512!' -depth 8 "PNG32:$ICON_512" || fail
cp "$ICON_512" "$MASKABLE_512" || fail

printf 'Generated app and web icons from "%s".\n' "$SOURCE"
