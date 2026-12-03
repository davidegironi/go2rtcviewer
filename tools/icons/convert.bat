@echo off
setlocal DisableDelayedExpansion

set "SOURCE=%~dp0go2rtc-viewer-icon.svg"
set "OUTPUT=%~dp0generated"
set "WEB=%~dp0..\..\web"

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

if not exist "%WEB%\icons" mkdir "%WEB%\icons"
if errorlevel 1 goto failed

call "%MAGICK_BIN%" "%OUTPUT%\icon.png" -resize 64x64! -depth 8 "PNG32:%WEB%\favicon.png"
if errorlevel 1 goto failed

call "%MAGICK_BIN%" "%OUTPUT%\icon.png" -resize 192x192! -depth 8 "PNG32:%WEB%\icons\Icon-192.png"
if errorlevel 1 goto failed
copy /Y "%WEB%\icons\Icon-192.png" "%WEB%\icons\Icon-maskable-192.png" >nul
if errorlevel 1 goto failed

call "%MAGICK_BIN%" "%OUTPUT%\icon.png" -resize 512x512! -depth 8 "PNG32:%WEB%\icons\Icon-512.png"
if errorlevel 1 goto failed
copy /Y "%WEB%\icons\Icon-512.png" "%WEB%\icons\Icon-maskable-512.png" >nul
if errorlevel 1 goto failed

echo Generated app and web icons from "%SOURCE%".
exit /b 0

:failed
>&2 echo Error: Icon conversion failed. Generated files may be incomplete.
exit /b 1
