# S7 FPS

Android-first Flutter video studio for PUBG and TikTok clips.

## Implemented in v0.2.0

- Pick one or multiple video files from the device.
- Preview the selected video with play/pause.
- Browse and remove videos from the current session list.
- Select a content preset (PUBG, TikTok, general) and a target-resolution preference.

## Not implemented yet

Real AI super-resolution, frame interpolation/FPS conversion, denoising, HDR processing, batch rendering/export, cloud inference, and subscriptions are **not** implemented by this build. The preset and resolution choices are currently project preferences only and do not alter the video. A production enhancement pipeline requires validated on-device models or a secured cloud inference service and a rendering/export pipeline.

## Build

GitHub Actions -> Build S7 FPS Android APK. Download the `S7-FPS-Android-APK` artifact after a successful run.
