@echo off
setlocal DisableDelayedExpansion

set "SOURCE=%~dp0go2rtc-viewer-icon.svg"
set "OUTPUT=%~dp0generated"

if not exist "%SOURCE%" (
    >&2 echo Error: SVG source not found: "%SOURCE%"
    exit /b 1
)

if defined MAGICK_BIN goto converter_ready
if exist "%~dp0imagemagick\magick.exe" (
    set "MAGICK_BIN=%~dp0imagemagick\magick.exe"
    goto converter_ready
)
for %%P in (magick.exe) do if not "%%~$PATH:P"=="" (
    set "MAGICK_BIN=%%~$PATH:P"
    goto converter_ready
)
>&2 echo Error: Extract ImageMagick 7 into "%~dp0imagemagick", install it on PATH, or set MAGICK_BIN.
exit /b 1

:converter_ready
call "%MAGICK_BIN%" -version
if errorlevel 1 goto failed

if not exist "%OUTPUT%" mkdir "%OUTPUT%"
if errorlevel 1 goto failed

call "%MAGICK_BIN%" -background none "%SOURCE%" -resize 1024x1024! -depth 8 "PNG32:%OUTPUT%\icon.png"
if errorlevel 1 goto failed

call "%MAGICK_BIN%" "%OUTPUT%\icon.png" -background black -alpha remove -alpha off -depth 8 "PNG24:%OUTPUT%\icon-ios.png"
if errorlevel 1 goto failed

echo Generated 1024x1024 PNG icons in "%OUTPUT%".
exit /b 0

:failed
>&2 echo Error: Icon conversion failed. Generated files may be incomplete.
exit /b 1
