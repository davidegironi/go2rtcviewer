# go2rtcviewer

A new Flutter project.

## Navigation

The hamburger menu is available only on the main camera dashboard and contains
Accounts, Settings and About. Other screens use the back button to return;
the menu has no redundant Cameras entry.

## Camera dashboard

The home dashboard uses the app name, Go2RTC Viewer, as its title.
The text filter above the server groups matches any part of a camera name,
ignoring case, across all configured servers. It is saved automatically and
restored when the app opens; clear the text to show all cameras again.
Server headers show the URL and connection status without the username.
Cameras without a saved snapshot show a no-photography icon.
Camera view can be set to List (the default), Small tiles, Medium tiles or
Large tiles. Tiles show a snapshot above the camera name, preserve image
proportions without cropping, and adapt their column count to the available
width. Tile names stay on one line and truncate with an ellipsis to keep tile
heights consistent. Account grouping, filtering, refresh and tap-to-open work in every view;
tiles display saved snapshots, not simultaneous live streams.
The dashboard refreshes at startup, with the refresh button, or by pulling down
on the list (even when it fits on screen). Returning from video only updates
local snapshots, without reconnecting accounts or reloading the camera list.
The last successful camera list is saved per account and restored offline;
cameras remain visible but disabled until that account connects successfully.
Removing an account also deletes its saved camera list.

## Settings

Each setting shows its current value. Tap the camera view, theme, aspect ratio or language row to
choose a replacement; dismissing the chooser leaves the value unchanged.
The camera view selection takes effect immediately and is restored on the next launch.
Theme choices are System default, Dark and Light. System default follows device
appearance changes; an explicit choice takes effect immediately and is restored
on the next launch.
The system language is read through Flutter's platform dispatcher, so startup
also works in browsers without calling the unsupported `dart:io` locale API.

## Camera audio

The speaker button at the top right of the camera viewer toggles listening.
Audio is on by default. The last choice is shared by all cameras and saved
across app restarts, including when switching to a camera without audio.
The button is disabled unless WebRTC negotiates an incoming audio track;
missing or unsupported audio does not prevent video playback. Codec support
depends on the platform and the go2rtc stream; no automatic transcoding or
microphone capture is added. Browsers may require user interaction before
allowing audible autoplay. Leaving or switching cameras stops the old audio.

## WebRTC platforms

Peer connections use `flutter_webrtc`'s cross-platform `createPeerConnection`
function, which selects the browser implementation on web and the native
implementation on Android, iOS and desktop. Do not use `RTCFactoryNative`
directly in shared code: it is not exported on web.

Run `flutter build web --debug` to check browser compilation.

## Android WebRTC

Keep `android.permission.ACCESS_NETWORK_STATE` in the main Android manifest.
Even receive-only playback starts WebRTC's native network monitor when ICE
gathering begins after `setLocalDescription`. Without this normal install-time
permission, `NetworkMonitorAutoDetect` throws a `SecurityException` and WebRTC
aborts the process (`SIGABRT` in `network_thread`, `jni/jvm.cc:81`).
No runtime permission prompt or secure-storage reset is required.

To regression-test on Android, run `flutter run -d emulator-5554`, open a camera,
and verify ICE gathering starts without a native abort. Retry and reopen the
viewer to check teardown as well. Capture Flutter output and `adb logcat -b all`
with credentials, URLs, and ICE secrets redacted. A Dart-only unit test cannot
exercise this Android network-monitor/JNI permission failure.

## WebRTC SDP answers

SDP answers must end with a line terminator before they reach native WebRTC.
The response parser keeps the media attributes intact and terminates the final
line with CRLF for both raw and JSON-wrapped answers. Trimming off that terminator
causes native Android/Windows SDP parsing to reject the final attribute (for
example `a=sendonly` or `a=inactive`) before ICE connectivity is tested, even when
the browser player works.

Run `flutter test test/helpers_test.dart` for the focused parser regression
tests. Device playback still needs a live stream to validate ICE and decoded
video frames.

The video renderer is attached using the incoming video track's ID. With
`flutter_webrtc` 1.7.0, omitting it sends the placeholder track ID `0`, which
Windows does not match to a real track; ICE and decoding can succeed while the
texture stays blank.
Initial attachment also waits for `setRemoteDescription` to complete, so Windows
has registered the native remote streams before the renderer looks them up.
Later track events can attach immediately; no timing delay is used.

## Camera snapshots

Local snapshot storage is supported on Android, iOS and desktop only.
On web, initialization skips `path_provider` (which has no web implementation),
capture and cleanup are disabled, and camera rows show the no-snapshot icon.
This keeps startup, camera lists and account removal independent of filesystem
APIs unavailable in browsers.

Snapshots are saved automatically when switching/leaving a camera or pausing
the app. Android's `captureFrame` returns JPEG data despite its temporary
`.png` filename; desktop returns PNG. Snapshot decoding detects the image format
from the bytes and saves a JPEG thumbnail. Updating a snapshot evicts the old
file image from Flutter's cache so the camera list displays the latest frame.
Capture failures are logged without credentials and do not interrupt playback.

Run `flutter test test/snapshot_service_test.dart` for format, previous-image,
and thumbnail-cache regression tests.
