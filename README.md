# go2rtc Viewer

A lightweight Flutter app for watching cameras served by one or more
[go2rtc](https://github.com/AlexxIT/go2rtc) servers.

Connect your servers, browse their cameras, and open a live WebRTC stream.
go2rtc Viewer does not connect directly to IP cameras, record video, or replace
your NVR. It is an independent project, not an official go2rtc application.

## Features

- Multiple servers, with cameras grouped by account.
- Search by camera name and choose a list or small, medium, or large tiles.
- Watch one live camera at a time; swipe left or right to switch cameras within
  the same account.
- Listen to camera audio when supported, with a saved mute preference.
- Camera thumbnails saved locally on Android, iOS, desktop, and in the browser.
- Light, dark, and system themes; Keep, Cover, and Stretch video modes.
- English, Italian, Spanish, French, and Russian, with automatic or manual
  language selection.
- Saved accounts and camera lists, so you do not need to configure every camera
  in the app.

## Android screenshots

These emulator screenshots use a fictional `demo.viewer` account and generated
camera illustrations for `entrance` and `garden`; they show no real credentials
or camera footage.

| Login | Camera list | Settings |
| --- | --- | --- |
| <img src="screenshots/android/login.png" width="240" alt="Android login screen with demo account details" /> | <img src="screenshots/android/camera-list.png" width="240" alt="Android camera list showing entrance and garden thumbnails" /> | <img src="screenshots/android/settings.png" width="240" alt="Android settings screen" /> |

The project targets mobile and also includes desktop and web runners. Playback
and codec support depend on the device, browser, and server configuration.
Browser thumbnails stay in that browser's local storage for the deployed origin.

## Getting the app

Download go2rtc Viewer from the [Google Play Store](https://play.google.com/store/apps/details?id=com.davidegironi.go2rtcviewer).

To run or build from source, follow the prerequisites and commands in the
[development guide](DEVELOPMENT.md#building-and-running). Android APK installation
instructions are included there.

## What you need

1. A running go2rtc server with at least one configured stream.
2. The server's HTTP/HTTPS address and its **go2rtc API username and password**.
   These are not necessarily the camera's own credentials.
3. Network access from your device to both the API and the WebRTC media endpoint.

Use HTTPS on untrusted networks. Plain HTTP sends Basic Authentication
credentials without encryption and should be limited to a trusted network.
A VPN is another way to keep your server off the public Internet.

## Set up go2rtc

Install go2rtc using its [installation instructions](https://github.com/AlexxIT/go2rtc#installation).
The following is a starting template for a server at `192.168.1.100` on a
trusted LAN. Merge it into your existing `go2rtc.yaml`; do not overwrite
unrelated settings.

```yaml
api:
  listen: ":1984"
  username: "viewer"
  password: "REPLACE_WITH_A_LONG_UNIQUE_PASSWORD"
  local_auth: true

streams:
  entrance:
    - "rtsp://CAMERA_USER:CAMERA_PASSWORD@192.168.1.101:554/STREAM_PATH"
  garden:
    - "rtsp://CAMERA_USER:CAMERA_PASSWORD@192.168.1.102:554/STREAM_PATH"

webrtc:
  listen: ":8555"
  candidates:
    - "192.168.1.100:8555"
```

Replace:

- The camera addresses, credentials, and `STREAM_PATH` with your cameras' RTSP
  URLs. Keep this file private: it contains real secrets once configured.
- `viewer` and the API password with the credentials you will enter in the app.
- `192.168.1.100` with the server address reachable from the viewing device.
  The explicit candidate is especially useful when go2rtc runs in Docker and
  advertises an otherwise unreachable container address.
- The stream names (`entrance`, `garden`) with the names you want in the app.
  The app loads them from go2rtc automatically.

Restart go2rtc after saving. First check that the streams play with **WebRTC**
in go2rtc's own web interface. Playback using a different protocol does not
prove that WebRTC media is reachable.

`local_auth: true` makes go2rtc check credentials even for localhost requests.
This matters especially behind a proxy on the same machine: go2rtc otherwise
bypasses authentication for localhost by default. Use a go2rtc version supporting
this setting and verify that unauthenticated API requests are rejected.

**Important:** go2rtc API credentials are not a viewer-only permission boundary.
The API also exposes server-management functionality. Restrict access to trusted
users and networks; do not expose an unauthenticated API.

### Ports and containers

| Purpose | Example port | Access needed |
| --- | --- | --- |
| HTTP API and WebRTC signaling | TCP 1984 | Device to go2rtc, or Caddy to go2rtc |
| WebRTC media | TCP and UDP 8555 | Device to the media address advertised by go2rtc |
| RTSP output | TCP 8554 | Not needed by this app; other clients/NVRs may use it |

These are example/default ports, not app requirements. If using Docker bridge
networking, publish the API port as needed and **both** `8555:8555/tcp` and
`8555:8555/udp`. Ensure the candidate contains the host's reachable address,
not only a container address.

The app's Server URL always identifies the **API**, not the RTSP or WebRTC port.
You do not enter a separate media port in the app; go2rtc advertises it during
connection negotiation.

## Optional: HTTPS with Caddy

This example assumes Caddy and go2rtc run on the **same host**, not in separate
containers, and you control `cameras.example.com`.

1. Point the domain's DNS record at your server/router's public address.
2. Allow/forward TCP ports 80 and 443 to Caddy for the usual automatic HTTPS
   setup. See [Caddy's HTTPS requirements](https://caddyserver.com/docs/automatic-https).
3. Change only the API listener in the go2rtc template to loopback, retaining
   its username, password, and `local_auth: true`:

   ```yaml
   api:
     listen: "127.0.0.1:1984"
     username: "viewer"
     password: "REPLACE_WITH_A_LONG_UNIQUE_PASSWORD"
     local_auth: true
   ```

4. Add this site to your `Caddyfile`, then validate and reload Caddy:

   ```caddyfile
   cameras.example.com {
       reverse_proxy 127.0.0.1:1984
   }
   ```

5. Restart go2rtc and connect the app to `https://cameras.example.com`, using
   the **same go2rtc credentials**.

Caddy forwards the Authorization header by default. Do not remove or replace it,
and do not add a separate Caddy login, SSO page, or proxy authentication layer:
the app authenticates directly against go2rtc.

If Caddy is on another host or in a separate container, loopback will not reach
go2rtc. Use an appropriate private upstream address/listener and firewall the API
so it is reachable only from the proxy and trusted administration devices.
Protect traffic on that link if it crosses an untrusted network.

### Remote video needs a separate media route

**Caddy's HTTP reverse proxy carries the API and signaling, not WebRTC media.**
Being able to sign in over HTTPS does not mean video can reach your device.

For example, with a static public IP and a router:

- Forward TCP and UDP 8555 to the go2rtc host's media port.
- Advertise that public address in go2rtc, while keeping the LAN candidate for
  local viewers:

  ```yaml
  webrtc:
    listen: ":8555"
    candidates:
      - "192.168.1.100:8555"
      - "203.0.113.10:8555"
  ```

`203.0.113.10` is a documentation-only address: replace it with your actual public
IP. If the external port differs from the internal one, advertise the external
port and map it to the listener. Do not forward the plain HTTP API port to the
Internet in this Caddy setup.

For dynamic addresses, CGNAT, restrictive firewalls, or TURN, consult the
[go2rtc WebRTC networking guide](https://github.com/AlexxIT/go2rtc/tree/master/internal/webrtc#webrtc-server).
Ordinary router forwarding will not work through ISP CGNAT. A VPN or a suitable
relay/network configuration may be needed.

## Connect and watch

1. Open the app and enter:
   - **Server URL:** for example, `http://192.168.1.100:1984` on a trusted LAN,
     or `https://cameras.example.com` through Caddy.
   - **Username / Password:** the values in go2rtc's `api` section.
2. Sign in. The app checks the stream list before saving the account.
3. Tap a camera to watch it.
4. Swipe left for the next camera or right for the previous one. Navigation
   stays within the account and does not wrap at either end.
5. Use the speaker button to mute/unmute supported incoming audio. Audio starts
   enabled; your choice is shared by all cameras and remembered across restarts.

The dashboard menu contains **Accounts**, **Settings**, and **About**.
Use Accounts to add another server, select an account, or remove one.
Adding the same server URL and username again updates its saved password after
successful verification. A failed addition leaves existing accounts connected.
Removing an account deletes its saved credentials, camera list, and thumbnails
from the app; it does not change the go2rtc server.

The camera-name filter is case-insensitive, works across accounts, and is saved
automatically. Clear it to show all cameras. Refresh with the toolbar button or
by pulling down on the dashboard.

Previously loaded cameras remain visible offline but cannot be opened until
their account reconnects. Returning from video updates local thumbnails without
reconnecting every server.

### Settings and thumbnails

- **Camera view:** List (default), Small tiles, Medium tiles, or Large tiles.
  Tiles show saved thumbnails, not multiple live streams.
- **Theme:** System default, Dark, or Light.
- **Aspect ratio:** Keep (default, no cropping), Cover (fill with cropping),
  or Stretch (fill with possible distortion).
- **Language:** follow the system, with English fallback, or choose a supported
  language manually.

Settings apply across accounts and are restored on the next launch.
On native platforms, thumbnails are captured when switching/leaving a camera
and on app pause when possible. A camera without a saved thumbnail shows a
placeholder. Thumbnails stay in the app's local storage and are not uploaded.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Cannot sign in | Use the API URL, including its non-standard port if any. Check device connectivity, certificate trust, and go2rtc API credentials, not camera credentials. |
| Credentials work locally but fail through Caddy | Retain `local_auth: true`, forward Authorization unchanged, and remove any additional proxy login. |
| Camera list loads, but video does not | Test WebRTC in go2rtc's web interface from the same network. Check media ports, Docker mappings, NAT, and advertised ICE addresses; HTTPS alone is not enough. |
| Video works but no audio | The stream must provide a codec supported by the receiving platform. The speaker button is disabled if no incoming audio track was negotiated. Browsers may require a user gesture for audible playback. |
| Some cameras are missing | Clear the saved name filter, refresh, and check the streams configured on that account's server. |
| No thumbnails in a browser | Snapshots are kept per browser and deployed origin. Revisit the camera to capture a frame, and check that browser storage is enabled and has not been cleared. |
| Browser build cannot reach the API | Check mixed-content restrictions (HTTPS page to HTTP API), certificate trust, and CORS. Native app requests are not subject to browser CORS. |

For a browser build on a different origin, consult
[go2rtc's API configuration](https://github.com/AlexxIT/go2rtc/tree/master/internal/api#configuration).
Its `api.origin: "*"` option enables cross-origin access; enable it only if
needed and understand that it broadens which websites can call the API.
CORS is not a replacement for authentication.

There is no automatic transcoding or microphone/talkback feature in this app.
If necessary, configure compatible video/audio on the camera or transcoding on
the server using [go2rtc's codec documentation](https://github.com/AlexxIT/go2rtc#codecs).

## Development

Architecture, functional requirements, build/test commands, and platform-specific
implementation notes live in [DEVELOPMENT.md](DEVELOPMENT.md).
