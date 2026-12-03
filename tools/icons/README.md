# Icon source and conversion

Keep [go2rtc-viewer-icon.svg](go2rtc-viewer-icon.svg) as the editable master.
Use [ImageMagick 7](https://imagemagick.org/download/) to convert it. No Flutter
packages or runtime changes are needed.

## Portable ImageMagick

The Windows x64 portable Q8 build of ImageMagick 7.1.2-36 is downloaded locally
into `imagemagick/`. It requires no installer, registry changes, or PATH changes.
The portable tools are ignored by Git; generated PNGs are kept in version control
so contributors and builds do not need ImageMagick unless the artwork changes.

On a fresh checkout, download the official
[Windows x64 portable archive](https://github.com/ImageMagick/ImageMagick/releases/download/7.1.2-36/ImageMagick-7.1.2-36-portable-Q8-x64.7z)
and extract its contents so that `imagemagick/magick.exe` exists next to these
scripts. Keep the included license, configuration files, and other dependencies.
For another OS or architecture, use a matching portable build from the official
download page, or install ImageMagick 7 on PATH. The Windows executable cannot
run natively on Linux or macOS.

## Conversion

From the repository root on Windows:

```bat
tools\icons\convert.bat
```

On Linux or macOS:

```sh
sh tools/icons/convert.sh
```

Both scripts work from any working directory and overwrite these generated
1024x1024 PNG files next to the scripts, plus the favicon and installable web
icons in `web/`:

- `generated/icon.png`: preserves the artwork's transparent outer corners.
- `generated/icon-ios.png`: fills the corners with black and exports RGB without
  an alpha channel, leaving platform rounding to iOS.

The scripts prefer the local portable build over PATH. To override discovery,
set `MAGICK_BIN` to the executable's full path, without embedded quotes or arguments:

```bat
set "MAGICK_BIN=C:\Apps\ImageMagick\magick.exe"
tools\icons\convert.bat
```

```sh
MAGICK_BIN="/custom/path/magick" sh tools/icons/convert.sh
```

Run conversion after changing the SVG and commit the updated PNGs with it.
Failures return a nonzero exit code; if conversion fails, do not use partial or
stale generated files.

## Google Play feature graphic

`generated/feature-graphic.png` is the 1024x500 Google Play feature graphic.
After regenerating the icon, run `python tools/icons/create-feature-graphic.py`
from the repository root to rebuild it. The script uses Pillow.

Flutter bundles `generated/icon.png` directly for the in-app splash, About page,
and drawer header. Regenerating it updates all three placements.

Flutter bundles `generated/icon.png` for in-app artwork. Android launcher icons
are generated from this asset by `flutter_launcher_icons`; configuration is in
the root `pubspec.yaml`. After changing the SVG, run the conversion script and
then `dart run flutter_launcher_icons`.

The conversion scripts generate the web favicon and manifest icons. They do not
configure native launch screens or Linux desktop integration.
