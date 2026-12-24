# Pixel Tablet camera: Home Assistant, Frigate, and go2rtc handoff

Last written: 2026-12-24, America/New_York.

This note records the diagnosis of the Pixel Tablet camera feed in Home Assistant. The live Home Assistant and Frigate configuration lives on the HA host. This repository does not contain that configuration. The investigation was read-only from the agent side. The user applied the configuration edits.

Credentials, Home Assistant tokens, and RTSP usernames or passwords are omitted on purpose. Do not copy them into this file.

## Current state, rechecked 2026-12-24

A read-only check from the home-LAN laptop on 2026-12-24 found the following. No files were changed during that check. Visual quality of the picture was not rechecked that day.

| Item | Observed |
| --- | --- |
| Home Assistant `http://192.168.4.219:8123` | HTTP 200 |
| HA go2rtc `http://192.168.4.219:1984` | HTTP 200 |
| Saved Pixel Tablet card | `type: iframe`, URL `http://192.168.4.219:1984/stream.html?src=pixel_tablet&mode=webrtc`, title `Pixel Tablet` |
| Card keys `mode`, `intersection`, `server` | Absent |
| HA `/config/go2rtc.yaml` `pixel_tablet` | `rtsp://ccab4aaf-frigate:8554/pixel_tablet` |
| HA go2rtc ffmpeg transcode line | Absent |
| HA `go2rtc.yaml` last write | 2026-12-21 15:01:50 ET |
| Frigate `go2rtc.streams.pixel_tablet` | `ffmpeg:rtsp` to `192.168.4.168:8554`, empty path |
| `#input=rtsp/udp` | Absent |
| Frigate `config.yaml` last write | 2026-12-21 15:40:31 ET |
| Frigate add-on | 0.18.4, state started |
| Frigate `pixel_tablet` `camera_fps` | Present in Frigate stats |
| HA entity `sensor.pixel_tablet_camera_fps` | Not present (HTTP 404) |
| `http://192.168.4.219:1984/api/frame.jpeg?src=pixel_tablet` | HTTP 200, `image/jpeg`, 20707 bytes |

A non-empty JPEG means go2rtc can currently decode a frame from `pixel_tablet`. It does not prove the picture is clean. On 2026-12-21 the user reported that Frigate, the go2rtc player, and VLC all showed a scrambled picture.

## What this integration is

The camera is a Pixel Tablet at `192.168.4.168` running Old Bird IPCam. The app serves RTSP on port 8554 with an empty path. The stream observed during the diagnosis was H.264 High level 3.1 (`avc1.64001F`) plus AAC.

The path that was working before the outage:

1. Old Bird IPCam on the tablet publishes RTSP.
2. The Frigate add-on (`ccab4aaf_frigate`, version 0.18.4) pulls that RTSP stream and restreams it with its own go2rtc, version 1.9.14.
3. Home Assistant has a separate go2rtc, version 1.10.0, listening on the LAN at port 1984. That instance already restreamed the other house cameras.
4. The Lovelace card was AlexxIT WebRTC Camera card v3.7.1, `type: custom:webrtc-camera`, stream name `pixel_tablet`.

Home Assistant itself is at `http://192.168.4.219:8123`, HA OS 18.5, version 2026.12.3 at the time of the diagnosis.

Two go2rtc servers exist, and they are easy to confuse:

- LAN ports 1984, 8554, and 8555 on `192.168.4.219` belong to Home Assistant's go2rtc.
- Frigate's go2rtc ports 1984, 8554, 8555, and Frigate ports 5000 and 8971, were not published on the LAN.
- The hostname `ccab4aaf-frigate` resolves only inside the Home Assistant docker network. A browser on the LAN cannot open it.
- Frigate's web UI is reached through Home Assistant ingress. Ingress is not a go2rtc `/api/ws` root, so it cannot be used as the WebRTC card `server`.

The WebRTC card `server` value must be an HTTP base URL of a go2rtc API, and it must end with a trailing slash. The card joins `api/ws` onto that base with URL joining. Without the trailing slash, a path such as a UUID is dropped and the browser opens Home Assistant's own websocket at `ws://192.168.4.219:8123/api/ws`.

## Original report

On 2026-12-21 the user reported that the Frigate camera card in Home Assistant was no longer receiving a feed, while the same camera still played inside the Frigate app. The user had updated the Frigate add-on earlier that day and suspected the update.

The card YAML at that moment was:

```yaml
type: custom:webrtc-camera
url: pixel_tablet
server: http://192.168.4.219:8123/2fb88db2-4274-4c3e-9b89-57f2026350db
title: Pixel Tablet
```

The card error in the screenshot was:

```text
400 ... ws://192.168.4.219:8123/api/ws?src=pixel_tablet
```

The user also said an earlier Frigate server link on the card had not worked.

## Thought process

The investigation started from the user's observation: Frigate could still show the camera, and Home Assistant could not. That made the camera itself a poor first suspect. If the tablet had stopped publishing, Frigate's live view should have failed too.

The card error was the next fact. The browser was opening Home Assistant's websocket, ` /api/ws`, and asking for `src=pixel_tablet`. That is not the go2rtc websocket. It is what the WebRTC card does when `server` is missing a trailing slash, or when `server` points at a Home Assistant URL that is not a go2rtc API root. The UUID in the pasted `server` value returned 404 when requested directly. So the original Home Assistant failure had a concrete card and URL cause, independent of whether the camera was healthy.

The next question was where `pixel_tablet` actually existed. Home Assistant's go2rtc stream list had the other cameras and did not have `pixel_tablet`. Frigate did have `pixel_tablet`. The card's `url: pixel_tablet` therefore named a stream that Home Assistant's go2rtc could not serve, even after the `server` URL was corrected.

Frigate could not be substituted as the card `server` from a LAN browser:

- `http://ccab4aaf-frigate:1984/` is an internal docker hostname.
- Publishing was off, so `http://192.168.4.219:1984/` was Home Assistant go2rtc, which did not have the stream.
- An RTSP URL is not a go2rtc HTTP API. Putting `server: rtsp://ccab4aaf-frigate:8554/pixel_tablet` produced "Server disconnected", which matched that mismatch.

The smallest change that matched the existing house pattern was to add `pixel_tablet` to Home Assistant's `/config/go2rtc.yaml`, pointing at Frigate's restream, and to remove the dead `server` so the card would use Home Assistant's own go2rtc. The user made that edit and restarted Home Assistant. After that, the card stopped showing the websocket 400 and stayed on Loading.

Loading was treated as a second problem. Several hypotheses were checked and none of them was confirmed as the cause of the later corruption:

- MSE codec list. The WebRTC card's MSE codec list omitted `avc1.64001F`. That could explain a format error on some players. The Front Door card briefly showed "No video with supported format and MIME type found." That error was on a different camera and cleared. It was not shown to be the Pixel Tablet failure.
- `mode: webrtc` and `mode: mse`. The user tried both. Neither restored the custom card at the time it was tried.
- `preview: false` and the default `intersection: 0.75`. The card editor can sit on Loading when the preview is not considered visible enough. `intersection: 0` was tried. The user later removed `mode: mse` and wrote that they had removed "interactions: 0". After that removal the feed stopped again. The visibility setting was a plausible reason for an editor stuck on Loading. It was not shown to scramble video.
- Transcoding. The user asked why transcoding would suddenly be required if the stream had worked before the Frigate update. That question was fair. A transcode line was added as an experiment: `ffmpeg:pixel_tablet#video=h264#audio=aac`. go2rtc did not start a transcode, because the RTSP producer already supplied H.264 and AAC. The line did not help, and it was later absent from the saved file.

A direct go2rtc player avoided the custom card entirely. An iframe to `http://192.168.4.219:1984/stream.html?src=pixel_tablet&mode=mse` played, and later the WebRTC mode of that player also played. Decoded frames advanced. The user then said the picture was bad or scrambled. That result mattered: the custom card was no longer the only broken piece. Playback could start, and the frames themselves were wrong.

The user then reported that the Frigate live view was also scrambled. At that point, further card edits were the wrong place to keep working. Frigate was receiving the camera and displaying the same corruption. The Home Assistant card, the go2rtc restream, and the Frigate player were all downstream of the camera pull.

Frigate's source line forced RTSP over UDP:

```text
ffmpeg:rtsp://192.168.4.168:8554/#input=rtsp/udp
```

UDP packet loss can scramble H.264. Removing `#input=rtsp/udp` was a reasonable next test, and it matched a common Frigate camera setup. The user removed it. The file was saved at 2026-12-21 15:40:31 ET. The user said the removal did not help. A restart after that save was not independently confirmed from logs at the time.

The decisive isolation test was VLC, opened directly to the tablet RTSP URL and bypassing Frigate and Home Assistant. The user reported that VLC was also corrupt, including when RTSP was forced to TCP. Corruption that survives a direct client, and survives TCP, is upstream of Frigate. The remaining candidates were the Old Bird IPCam encoder, the tablet, or the network path to the tablet. The user said nothing had changed on the device.

Wi-Fi was checked because a wireless tablet can drop or delay packets. From the laptop, the router and Home Assistant stayed around 2 to 4 ms with 0% loss. The tablet median was about 6 to 10 ms, with spikes to 179 ms, and one 20-ping stream test showed 5% ping loss. The laptop Wi-Fi link was about 1201 Mbps, and the stream was about 3.5 Mbps. Later the user reported a transmit link speed of 816 Mbps. Those numbers show an uneven path to the tablet. They do not prove media packet loss, and TCP corruption in VLC is harder to explain by ordinary UDP loss alone.

The Frigate update remained a possible coincidence. The user associated the start of the problem with the update. The later evidence did not support rolling Frigate back as the first repair: the same corruption appeared in VLC with Frigate out of the path. A rollback was not recommended solely because of the update timing.

On 2026-12-21 the user said they would check again the next day and asked whether `#input=rtsp/udp` should be added back. The advice was to leave UDP removed. The 2026-12-24 file check shows that suffix is still absent. Whether the picture recovered after 2026-12-21 was not rechecked visually on 2026-12-24.

## Timeline

Times are America/New_York on 2026-12-21 unless noted.

| When | What happened |
| --- | --- |
| Earlier that day | User updated the Frigate add-on. Later the installed version was 0.18.4. |
| Report | Home Assistant card had no feed. Frigate app still showed the camera. |
| First diagnosis | Card `server` UUID URL was wrong. Missing trailing slash sent the card to Home Assistant `/api/ws`, which returned HTTP 400. |
| Frigate server attempt | A Frigate server URL on the card had already failed. LAN `:1984` was Home Assistant go2rtc. Frigate ports were unpublished. |
| RTSP in `server` | `server: rtsp://ccab4aaf-frigate:8554/pixel_tablet` produced "Server disconnected". |
| 13:49:40 | User saved `pixel_tablet: rtsp://ccab4aaf-frigate:8554/pixel_tablet` in `/config/go2rtc.yaml`. |
| 14:14 | User restarted Home Assistant. |
| After restart | Custom card stayed on Loading. Front Door briefly showed a MIME-type error, then recovered. |
| Experiments | `mode: webrtc`, `mode: mse`, `intersection: 0`, and the ffmpeg transcode line did not produce a stable clean card. The transcode line did not run. |
| 15:01:50 | Current last-write time of HA `go2rtc.yaml`. The ffmpeg line is absent in the 2026-12-24 read. |
| User report | Playback started after a restart, still in MSE, and slow. |
| User report | Feed stopped after the user removed `mode: mse` and what they called "interactions: 0". |
| Iframe check | go2rtc `stream.html` played. The user said the picture was scrambled. |
| User report | Frigate live view was also scrambled. Frigate MSE showed a horizontal tear, about 0.04 s latency, and 0.00% dropped frames. |
| Device | Camera app identified as Old Bird IPCam. User said nothing changed on the device. |
| 15:13 | Frigate restart logs showed a brief nginx auth 502 to `127.0.0.1:5001`. The error cleared after FastAPI started. This was a startup race, not the card failure. |
| 15:40:31 | Frigate `config.yaml` saved with `#input=rtsp/udp` removed. User said removal did not help. |
| Isolation | VLC direct to the tablet was corrupt. Forcing TCP did not change it. |
| Network | Tablet ping latency spiked. Router and Home Assistant pings stayed stable. |
| End of day | User would recheck later. Advice: leave UDP removed. |
| 2026-12-24 | User asked for this handoff. Config files were unchanged since 2026-12-21. Card is the go2rtc iframe. A JPEG frame was returned. Picture quality was not visually rechecked. |

## What failed, and why

| Attempt | Result | Why it failed or why it was set aside |
| --- | --- | --- |
| Card `server` set to the Home Assistant UUID URL without a trailing slash | HTTP 400 on `ws://192.168.4.219:8123/api/ws?src=pixel_tablet` | URL join dropped the UUID path. The request hit Home Assistant, not go2rtc. The UUID path itself returned 404. |
| Card `server` set to a Frigate host or Frigate RTSP URL | Did not play. RTSP form showed "Server disconnected". | `ccab4aaf-frigate` is not reachable from a LAN browser. Frigate go2rtc ports were unpublished. `server` must be an HTTP go2rtc API base, not RTSP. |
| Use Home Assistant port 1984 as if it were Frigate | Stream missing until `pixel_tablet` was added to HA go2rtc | Port 1984 on the LAN is Home Assistant go2rtc. |
| `camera.pixel_tablet_2` MJPEG from the Frigate integration | 0-byte frames | Frigate was asked for JPEG from an H.264 source, and that path returned empty frames. This was a separate entity from the live card. |
| Add `pixel_tablet` to HA go2rtc and drop the dead `server` | Websocket 400 stopped. Card stayed on Loading. | This fixed the original routing error. It did not produce a stable picture. |
| `mode: webrtc`, `mode: mse` | Did not restore the custom card when tried | Mode changes did not address a scrambled source, and they did not by themselves make the card reliable. |
| `ffmpeg:pixel_tablet#video=h264#audio=aac` | No change | go2rtc kept the existing H.264/AAC producer and did not transcode. |
| Remove `#input=rtsp/udp` | User said the picture stayed corrupt | UDP was a plausible cause. The later VLC test showed corruption even on a direct TCP pull. |
| VLC, default and TCP | Corrupt | Moved the fault upstream of Frigate and Home Assistant. |
| Iframe to go2rtc `stream.html` | Playback started. User said the picture was bad. | Useful as a player that avoids the custom card. It cannot repair a corrupt source. |

## What was left in place

As of the 2026-12-24 read, the working player path that had been verified on 2026-12-21 is still the saved card:

```yaml
type: iframe
url: "http://192.168.4.219:1984/stream.html?src=pixel_tablet&mode=webrtc"
aspect_ratio: 56.25%
title: Pixel Tablet
```

The 2026-12-24 read confirmed `type`, `url`, and `title` on the saved card. If the iframe height is wrong, add `aspect_ratio`.

This iframe is LAN HTTP only. A dashboard opened over HTTPS may block the HTTP iframe. The WebRTC mode of `stream.html` does not carry audio. MSE mode can carry audio when the browser accepts the codecs.

Home Assistant go2rtc still pulls Frigate's restream:

```yaml
pixel_tablet:
  - rtsp://ccab4aaf-frigate:8554/pixel_tablet
```

That URL works only from inside the Home Assistant host network, which is where HA go2rtc runs. It is not a URL for a laptop browser.

Frigate still pulls the tablet with `ffmpeg:rtsp` at `192.168.4.168:8554`, empty path, and without `#input=rtsp/udp`. Leave that UDP suffix off unless a later test shows UDP is required for this camera. Adding it back was not recommended on 2026-12-21, because removing it had not been the fix and the direct VLC pull was already corrupt.

The custom WebRTC card was the original dashboard card. It is not the saved card now. If it is restored later, `url` should be `pixel_tablet`, and `server` should be omitted so the card uses Home Assistant go2rtc. If a `server` is set, it must be the HA go2rtc HTTP API with a trailing slash, for example `http://192.168.4.219:1984/`. Do not point the card at Frigate ingress, at `ccab4aaf-frigate`, or at an RTSP URL.

## How to tell the two failures apart

Use this order. It matches the diagnosis.

1. Open the camera in Frigate. If Frigate is scrambled, stop editing the Home Assistant card.
2. Open VLC on a LAN machine directly to the tablet RTSP URL, with credentials entered in VLC and not stored in this repo. If VLC is scrambled, the fault is the tablet app, the tablet, or the path to the tablet.
3. If VLC is clean and Frigate is scrambled, compare Frigate's pull settings, then Frigate logs, then whether a Frigate restart was actually done after the last config save.
4. If Frigate is clean and Home Assistant is not, check that HA go2rtc lists `pixel_tablet`, that `http://192.168.4.219:1984/stream.html?src=pixel_tablet` plays, and only then debug the Lovelace card.
5. If the card shows HTTP 400 to `/api/ws`, inspect `server` before inspecting the camera. A missing trailing slash is enough to cause that error.

## Open items

These were still open after 2026-12-21. The 2026-12-24 check did not close them.

- Whether the scrambled picture is still present. The user planned to look again after 2026-12-21. No visual recheck was done on 2026-12-24. A 20707-byte JPEG only shows that a frame can be decoded.
- A tablet reboot was suggested and was not confirmed as done.
- A screenshot of Old Bird IPCam hardware-acceleration and encoder settings was requested and was not received.
- Whether the Old Bird stream is stable after the tablet has been idle, and whether the app's RTSP port and empty path are unchanged.
- Whether tablet Wi-Fi latency spikes line up with visible corruption. The ping test was suggestive only.
- Do not roll back Frigate solely because the problem was noticed after the add-on update. Revisit that only if VLC is clean and Frigate is not.
- `sensor.pixel_tablet_camera_fps` was absent in Home Assistant on 2026-12-24. Frigate stats still exposed `camera_fps` for `pixel_tablet`. If a dashboard depends on that HA sensor, the Frigate integration entity list needs a separate check.

## Constraints that still apply

- Do not publish Frigate ports only to make a browser URL work, unless that change is explicitly wanted. The current HA go2rtc restream already gives the LAN a player on port 1984.
- Do not use `http://ccab4aaf-frigate:1984/` in a LAN browser. That name is internal to Home Assistant.
- Do not put tokens, passwords, or RTSP credentials in dashboard YAML that gets pasted into chat or committed here.
- Agent diagnosis of this setup has to run from a machine on the home LAN. The cloud environment cannot reach `192.168.4.219`.
- Home Assistant and Frigate configuration should stay unchanged unless the user asks for a specific edit.

## Files involved

These paths are on the Home Assistant host, reached during the diagnosis over Samba. They are not files in this repository.

| Path | Role |
| --- | --- |
| `\\192.168.4.219\config\configuration.yaml` | Home Assistant config. go2rtc is part of the running HA setup. |
| `\\192.168.4.219\config\go2rtc.yaml` | HA go2rtc streams, including `pixel_tablet`. |
| `\\192.168.4.219\config\.storage\lovelace.lovelace` | Saved dashboard, including the Pixel Tablet card. |
| `\\192.168.4.219\config\custom_components\webrtc\` | AlexxIT WebRTC integration used by the original card. |
| `\\192.168.4.219\addon_configs\ccab4aaf_frigate\config.yaml` | Frigate config, including the `pixel_tablet` go2rtc source. |
| `\\192.168.4.219\addon_configs\ccab4aaf_frigate\config.yaml_bkup` | Backup seen during the diagnosis. |

Other house cameras in HA `go2rtc.yaml` at the start of the diagnosis were `backyard`, `camera_1`, `front_door`, `garage`, and `service_yard`. Each used a Reolink RTSP substream plus an ffmpeg audio line. Those entries are unrelated to the Pixel Tablet fault, except that they show the existing HA go2rtc pattern the `pixel_tablet` restream was added to.
