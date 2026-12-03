# go2rtc Viewer: development and specification

This is the shared reference for contributors and coding assistants. It
consolidates the original functional specification and the implementation notes
previously kept in the README. User-facing setup and operation belong in
[README.md](README.md); keep configuration examples there rather than duplicating
them here.

The requirements below describe intended behavior, not a claim that every
platform or deployment scenario has been manually verified. Platform and
integration checks still require the appropriate device and a live server.

## Product scope

go2rtc Viewer is an independent, lightweight Flutter viewer for one or more
go2rtc installations. Use the name **go2rtc Viewer** consistently in user-facing
branding, titles, splash, About, and any distribution. Do not present it as an
official go2rtc product.

Use `tools/icons/generated/icon.png` for the shared in-app logo on the Flutter
splash, About page, and above the app name in the drawer header. It is bundled
directly as a Flutter asset; regenerate it using
[the icon conversion scripts](tools/icons/README.md) when changing the artwork.
Native launch screens and launcher icons are configured separately.

The data path is:

```text
IP cameras -> go2rtc -> WebRTC -> go2rtc Viewer
                 |
                 +-> HTTP API: stream discovery and SDP signaling

NVR recording remains outside the viewer.
```

go2rtc is the only source of the stream list. Do not introduce a separate backend,
static camera configuration, direct RTSP playback, NVR management, recording,
microphone capture, or automatic transcoding without a new requirement.
Connection reliability, multi-account isolation, resource cleanup, simple UI,
localization, and private credential storage take priority over extra features.

## Building and running

### Prerequisites

- Flutter with a bundled Dart SDK satisfying `^3.14.0`, as required by
  [pubspec.yaml](pubspec.yaml). Check `flutter --version`; an older Flutter SDK
  may bundle an incompatible Dart version.
- The [Flutter toolchain](https://docs.flutter.dev/get-started/install) for your
  target: Android SDK for Android; Xcode on macOS for iOS/macOS; Visual Studio
  with Desktop development with C++ for Windows; the documented Linux desktop
  dependencies for Linux; or a supported browser for web.
- A go2rtc server for live integration testing; not needed by unit/widget tests.

Run commands from the repository root:

```sh
flutter doctor
flutter pub get
flutter gen-l10n
flutter devices
flutter run -d <device-id>
```

Replace `<device-id>` with an ID reported by `flutter devices`. Use the host
platform required by the target; the presence of a platform runner does not
certify playback on that platform.

### Build artifacts

| Target | Command | Output / notes |
| --- | --- | --- |
| Android APK | `flutter build apk --release` | `build/app/outputs/flutter-apk/app-release.apk` |
| Android app bundle | `flutter build appbundle --release` | `build/app/outputs/bundle/release/app-release.aab`; configure production signing before distribution |
| Windows | `flutter build windows --release` | `build/windows/x64/runner/Release/` for the default x64 build; distribute the whole bundle |
| Web | `flutter build web --release` | `build/web/`; serve via an HTTP server, preferably HTTPS, not by opening the files directly |
| iOS | `flutter build ios --release` | Requires macOS, Xcode, and appropriate signing/provisioning |
| macOS | `flutter build macos --release` | Requires macOS and Xcode |
| Linux | `flutter build linux --release` | Requires the Linux desktop toolchain |

For Android, transfer the APK to your device and open it to install (allow
installation from that source if prompted), or use `flutter install -d <device-id>`
with a connected device. Store publication, production signing, and release
availability are separate from successfully building locally.

### Android release signing

The Android application ID is `com.davidegironi.go2rtcviewer`. Keep this ID
and your signing key stable for future updates. Debug builds use the automatic
debug key; release builds require your own key and never fall back to debug signing.

On Windows, run this once from the repository root (use `keytool` from your JDK):

```powershell
keytool -genkeypair -v -keystore android\app\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
Copy-Item android\key.properties.example android\key.properties
```

Enter passwords and certificate details interactively, not as command-line
arguments. Edit `android/key.properties` locally, replacing both password
placeholders with the passwords entered above. If you pressed Enter to reuse
the keystore password for the key, use that same password for both properties.
`storeFile` is relative to `android/app`; an absolute Windows path must use
escaped backslashes in this Java properties file.

The keystore, `key.properties`, and local `_keys/` folder are ignored by Git.
Never commit or share signing material.
Keep secure backups of the keystore and passwords outside this checkout before
distributing a release. Do not generate a different key for each build.

Build both distribution formats:

```powershell
flutter build apk --release
flutter build appbundle --release
```

The APK is for direct installation; the AAB is uploaded to Google Play and
cannot be installed directly. For a new Play app, enroll in Play App Signing:
this local key can serve as the upload key, while Google manages the app-signing
key. Play-delivered APKs and directly distributed APKs must have matching signing
certificates to update each other; plan the signing arrangement before publishing
through both channels. A previous debug installation (or one with the old
`com.example.go2rtcviewer` ID) is not an update target for this release.

Before each published update, increase the build number in `pubspec.yaml`
(`0.1.0+4` currently means version name `0.1.0`, version code `4`). Building
successfully does not verify playback: test the release on a physical Android
device, including server login, WebRTC video/audio, and thumbnails. Google Play
also requires a developer account, store listing, privacy/data-safety declarations,
and compliance with its current target SDK and testing requirements.

### Validation

```sh
flutter analyze
flutter test
```

Use the smallest relevant test selection during a change. For example:

```sh
flutter test test/helpers_test.dart test/dio_utils_test.dart
flutter test test/snapshot_service_test.dart
flutter test test/camera_audio_test.dart test/webrtc_audio_test.dart
flutter test test/settings_cubit_test.dart test/settings_screen_test.dart
flutter test test/navigation_test.dart test/camera_list_screen_test.dart
```

For changes to shared platform code, also check browser compilation:

```sh
flutter build web --debug
```

Tests and compilation do not establish that ICE connects or that real video/audio
is decoded. Use the manual checks below for those outcomes.

## Architecture and conventions

The stack is Flutter/Material 3, Dart, `flutter_bloc` Cubits, Equatable, GetIt,
Dio, `flutter_webrtc`, Flutter Secure Storage, SharedPreferences, `path_provider`,
and Flutter ARB localization with `intl`. Use the versions and lockfile already
in the repository rather than adding alternative frameworks.

| Location | Responsibility |
| --- | --- |
| [lib/main.dart](lib/main.dart) | Initialize platform services and register GetIt singletons |
| [lib/main/](lib/main/) | Root providers, Material app, theme, and routing |
| [lib/models/](lib/models/) | Accounts, cameras, and immutable app settings |
| [lib/services/](lib/services/) | HTTP, authentication, accounts, persistence, snapshots, and WebRTC |
| [lib/state/](lib/state/) | Session, login, cameras, viewer, and settings Cubits/states |
| [lib/screens/](lib/screens/) | Screens consuming state via BlocBuilder/BlocListener |
| [lib/widgets/](lib/widgets/) | Shared UI elements |
| [lib/utils/](lib/utils/) | Dio configuration/error mapping, constants, and parsing helpers |
| [lib/l10n/](lib/l10n/) | ARB source translations and generated localization code |
| [test/](test/) | Unit and widget regression tests |

Service responsibilities:

- `Go2rtcService`: authenticated stream discovery and SDP signaling via Dio.
- `AuthService`: validate the API URL and verify access through stream discovery.
- `AccountService`: account addition, selection, restoration, and removal.
- `StorageService`: accounts, last active account, and per-account cached streams
  using Flutter Secure Storage.
- `SettingsService`: global non-sensitive preferences using SharedPreferences.
- `SnapshotService`: local capture, JPEG encoding, lookup, pruning, and deletion.
- `WebRTCService`: one peer connection, remote tracks/renderers, ICE, and teardown.

Keep network/persistence logic out of widgets. Reuse the existing Dio helpers and
typed `AppErrorCode` mapping, and localize user-visible errors.
Preserve the project's Bloc/Cubit state and dependency-injection patterns.

The original specification referred to a local `_reference` app for architectural
inspiration. It is not part of this checkout and is not a build prerequisite.
Follow the checked-in patterns; if that reference is supplied later, reuse only
its architecture/library conventions, not domain code, assets, strings, or
branding. Product requirements take precedence over reference-app behavior.

## Functional requirements

### Startup, accounts, and privacy

- Show the splash while initializing, without an unnecessary artificial delay.
  With no accounts, open login; otherwise restore saved accounts and the last
  active account, attempt connection, and provide retry/account choice on failure.
- Login and Add account use only Server URL, Username, and Password.
  Accept complete HTTP/HTTPS API URLs with optional ports. Do not require Caddy
  or ask for a WebRTC port.
- Validate reachability, authentication, and stream response before saving a new
  account. Distinguish invalid URL, authentication, network, and response errors
  as far as the existing error model allows.
- Identify accounts by normalized URL and username, allowing different identities
  on the same server. Adding/selecting one must not remove other accounts.
  Re-adding an existing identity replaces its credentials only after successful
  verification. Failed additions keep the current session and form intact.
  Close the add form on its own login success, even if session values are unchanged.
- Store credentials through Flutter Secure Storage only. Never put passwords in
  URLs, SharedPreferences, logs, screenshots, test fixtures, or example configs.
  Basic Auth header encoding is not encryption: external access requires HTTPS.
- Account removal requires confirmation. Release related playback and remove
  only that account's credentials, snapshots, cached stream list, and session
  data. Never modify go2rtc configuration. If needed, choose a remaining account;
  return to login when none remain.
- API credentials are go2rtc's own credentials. A proxy forwards them; it must
  not replace authentication with a second login flow.

### Dashboard and navigation

- Title the dashboard go2rtc Viewer. Group cameras by account, showing server URL
  and status without the username in group headers. Keep failed accounts
  identifiable without preventing use of healthy accounts.
- Preserve stream names exactly as returned by go2rtc; do not translate them.
  Camera taps open that account's stream. Missing snapshots use a no-photography
  placeholder.
- Support List (default), Small tiles, Medium tiles, and Large tiles. Tiles adapt
  to width, preserve snapshot proportions without cropping, and keep camera names
  to one ellipsized line. They are saved images, not simultaneous live streams.
- Filter camera names across all accounts using a case-insensitive substring.
  Save/restore the filter; clearing it restores the full list.
- Refresh at startup, after account changes, with the refresh button, and with
  pull-to-refresh even on a short list. Returning from video refreshes local
  snapshots only, without reauthenticating/reloading all accounts.
- Save the last successful stream list per account and restore it offline.
  Cached cameras remain visible but disabled until their account connects.
  A failed refresh must not replace a good cache with an empty list.
- Keep the hamburger menu on the dashboard only, containing Accounts, Settings,
  and About. Secondary screens use back navigation. Do not restore the obsolete
  Cameras menu entry from the original specification.
- About includes the app name, logo/icon, description, version, independent-project
  disclaimer, and applicable license information; a repository link is optional.

### Viewer and audio

- Use WebRTC exclusively, with at most one active peer connection.
  Show connection/loading state, errors, retry, and a way back.
- Swipe left/right to next/previous camera in the supplied dashboard order within
  one account. Do not cross accounts or wrap at the ends. Show name and position.
- Capture a snapshot before switching/leaving when possible, stop the old audio
  and video, and release its tracks, renderers, and peer before the next session.
- Adapt to portrait/landscape without needlessly reconnecting or interfering with
  system/back gestures.
- Apply Keep (default), Cover, or Stretch globally.
- Receive audio only. Default to enabled and persist the last mute choice across
  all cameras and restarts, including visits to silent cameras.
  Disable the speaker button unless an incoming audio track was negotiated.
  Missing/unsupported audio must not block video.
- Codec support depends on the platform and stream. Browsers may require user
  interaction before audible playback. Do not add microphone capture or silently
  introduce transcoding.

### Snapshots

- Capture the displayed video track, not an NVR/server snapshot endpoint.
  Store one JPEG per account/stream using safe identifiers. Native platforms use
  app-private files; web uses browser-local storage.
- Capture on switching/leaving and attempt capture on app pause; forced suspension
  or termination cannot guarantee a final frame.
- Keep the previous image if capture fails. Log failures without credentials and
  do not interrupt playback.
- Prune removed streams only after a successful list refresh. Account removal
  deletes only that account's snapshots. Do not upload snapshots.
- On web, persist thumbnails in browser-local storage, keyed by account and
  stream. Keep snapshots local, prune removed streams, and delete snapshots with
  their account just as on native platforms.

### Settings and localization

- Global persisted settings: camera view, theme (System default/Dark/Light),
  aspect ratio (Keep/Cover/Stretch), language mode/override, saved camera filter,
  and audio preference.
- Settings rows show current values. Camera view, theme, aspect ratio, and language
  use choosers; dismissing a chooser leaves the value unchanged.
  Changes take effect immediately and survive restart.
- System theme follows device appearance. System language is detected afresh at
  startup; unsupported languages fall back to English. A manual language override
  wins over device language.
- Support English (`en`), Italian (`it`), Spanish (`es`), French (`fr`), and Russian
  (`ru`). Localize all UI/errors/confirmations, but never stream names.
- Edit ARB sources in [lib/l10n/](lib/l10n/) and run `flutter gen-l10n`.
  [l10n.yaml](l10n.yaml) configures output under `lib/l10n/generated`.
  Do not hand-edit generated localization Dart files.

## HTTP and WebRTC contract

Current requests in [Go2rtcService](lib/services/go2rtc_service.dart):

| Operation | Request | Expected response |
| --- | --- | --- |
| Verify access / list streams | `GET /api/streams` | JSON object keyed by stream name; a `{"streams": {...}}` wrapper is also accepted |
| Start WebRTC | `POST /api/webrtc?src=<encoded-stream-name>` with `Content-Type: application/sdp` and raw offer SDP | Raw answer SDP; parser also accepts supported JSON-wrapped answers |

Both carry the account's HTTP Basic credentials in the `Authorization` header,
never in the URL. Each request uses a Dio instance configured for that account.
The current connect/send/receive timeouts are ten seconds.

Verify schema, method, authentication, and answer formats against the actual
go2rtc version when changing this integration. Do not assume all versions are
identical or treat successful authentication as proof of media connectivity.

The server's ICE candidates determine media addresses and ports. Never derive
the media port from the API URL or hardcode 8555 as a client requirement.
Direct, NAT, and reverse-proxied HTTP access must use the same authentication
model. Caddy handles HTTP/signaling, not UDP media forwarding. See the
[user deployment examples](README.md#optional-https-with-caddy) for listener,
`local_auth`, firewall, Docker, and NAT setup.

The current client uses Cloudflare and Google STUN servers. It waits until a
server-reflexive candidate is available or gathering completes before sending
the local description, with a fifteen-second gathering timeout. It has no
user-configurable client TURN settings. Do not promise that arbitrary NAT/CGNAT
deployments will work without additional network/server configuration.

## Platform-specific implementation notes

### Cross-platform WebRTC and locale detection

Use `flutter_webrtc`'s top-level `createPeerConnection`, which selects the browser
or native implementation. Do not use `RTCFactoryNative` in shared code: it is
not exported on web.

Read system language through Flutter's platform dispatcher, not `dart:io` locale
APIs unavailable in browsers.

### Android network monitor

Keep both `android.permission.INTERNET` and
`android.permission.ACCESS_NETWORK_STATE` in the
[main Android manifest](android/app/src/main/AndroidManifest.xml).
The Internet permission must not be limited to debug/profile manifests:
release builds need API and media network access too.
Even receive-only playback starts the native network monitor when ICE gathering
begins after `setLocalDescription`. Without this install-time permission,
`NetworkMonitorAutoDetect` throws `SecurityException` and WebRTC can abort with
`SIGABRT` in `network_thread` (`jni/jvm.cc:81`).

No runtime prompt or secure-storage reset is required. Regress on an emulator or
device with `flutter run -d <device-id>`, open a camera, then retry/reopen it to
exercise teardown. Capture Flutter output and `adb logcat -b all` only with
credentials, private URLs, and ICE secrets redacted. Dart-only tests cannot
exercise this native/JNI failure.

### macOS sandbox networking

Keep `com.apple.security.network.client` enabled in both
[DebugProfile.entitlements](macos/Runner/DebugProfile.entitlements) and
[Release.entitlements](macos/Runner/Release.entitlements). The sandbox's server
permission alone does not permit outgoing API or WebRTC connections.

### Connection cancellation and Stretch rendering

Leaving or replacing a viewer invalidates pending setup immediately. Serialize
native resource creation and cleanup, check cancellation after asynchronous
steps, and discard late signaling answers. A late peer or renderer must be
released before starting another connection; stale results must not update
the viewer state. Reopening also waits for the previous snapshot and teardown.

Use `RTCVideoView` in every aspect mode, including Stretch. A bare Flutter
`Texture` bypasses the plugin's browser rendering. Stretch scales a video-sized
view with `BoxFit.fill` and updates its size when video dimensions or rotation
change.

### SDP termination and Windows renderer attachment

Keep media attributes intact and terminate the final SDP answer line with CRLF,
for raw and JSON-wrapped answers. Trimming off the terminator can make native
Android/Windows reject the final attribute (`a=sendonly`, `a=inactive`, etc.)
before ICE is tested, even when browser playback works.

Attach video using the incoming track's actual ID. With `flutter_webrtc` 1.7.0,
omitting it supplies placeholder ID `0`, which Windows cannot match: ICE and
decoding may succeed while the texture stays blank.

Initial attachment must wait for `setRemoteDescription` to complete so Windows
has registered remote streams. Queue early track events; later events may attach
immediately. Do not replace this ordering with an arbitrary delay.

### Snapshot formats and cache

Skip `path_provider` initialization on web; no web implementation is available.
This must not break startup, camera discovery, or account removal.

Android `captureFrame` can return JPEG bytes despite a temporary `.png` filename;
desktop returns PNG. Detect format from bytes, then encode the saved JPEG.
Evict the previous `FileImage` cache entry after updating a snapshot so the
dashboard shows the new image.

Snapshot filenames use a lowercase SHA-256 digest of the exact stream name,
keeping punctuation, whitespace, Unicode, and case-only names separate even on
case-insensitive filesystems. Pruning uses the same identifiers. Legacy
sanitized-name thumbnails are not reused because their camera identity may be
ambiguous; they are pruned on the next successful refresh and regenerated when
the camera is viewed.

## Manual acceptance checks

Use a real server/device for the checks not covered by unit/widget tests:

- **Accounts:** first launch, valid/invalid credentials, multiple servers,
  two identities on one server, selecting accounts, unavailable account alongside
  a healthy one, removing an inactive/active/last account, and restart restore.
- **Connectivity:** LAN IP, hostname/custom API port, HTTPS, direct access,
  Caddy with original auth, NAT, default/custom media port, and unreachable ICE
  candidates. Confirm unauthenticated requests are rejected through the proxy.
- **Dashboard:** grouping/status, filtering and clearing, all four views,
  short-list pull-to-refresh, offline cache, deleted streams, and returning from
  video without a new server refresh.
- **Playback:** actual decoded frames, supported audio and silent cameras,
  persistent mute, retry/reconnect, first/last/single-camera swipe boundaries,
  rotation, and release of the previous connection/audio.
- **Snapshots:** switch/leave/pause capture, JPEG/PNG inputs, failed capture
  preserving the old image, fresh thumbnail after replacement, separation across
  accounts, pruning, removal cleanup, and web placeholders.
- **Preferences:** all aspect ratios/themes/view modes, immediate changes,
  restart persistence, automatic/manual language, unsupported locale fallback,
  and longer translated strings.

Record which platform, go2rtc version, network route, and actual outcomes were
tested. Do not describe a compilation check as an end-to-end playback test.

## Optional private test environment

Some local checkouts contain `_llm/test_account.txt` with private test access.
The entire `_llm/` directory is ignored by [.gitignore](.gitignore); it is not
required to build the app and must remain untracked.

- Read private credentials only when a live test needs them. Never copy them into
  source, tests, translations, documentation, examples, logs, or commit messages.
- For explicitly configured integration tooling, load secrets at runtime from
  the private file or environment. Normal app login still takes user input.
- Use a supplied test server read-only: discover streams and open playback
  sessions, never change its configuration or streams.
- If access fails, report it without disclosing secrets; do not guess credentials
  or bypass authentication.

The historical `_llm/Specification.md` is superseded by this tracked guide.
It is not a second source of requirements. Keep this guide current for technical
changes and the README current for user-visible behavior and setup.
