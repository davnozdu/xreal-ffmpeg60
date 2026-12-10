# Private FFmpeg 6.1 for the XREAL One Pro glasses

[![Sponsor](https://img.shields.io/badge/Sponsor-GitHub%20Sponsors-EA4AAA?logo=github&logoColor=white)](https://github.com/sponsors/davnozdu)

The build of FFmpeg that `xreal-one-pro-player` runs on the glasses, kept here as a
binary plus its recipe, because /usrdata on the glasses is the only other copy.

## Why it exists

The firmware ships FFmpeg 6.0, which has **no VP9 decoder at all**, so every VP9 stream
(YouTube, most web video) fell back to nothing or to a slow path. This 6.1 build is
loaded by the player through `LD_PRELOAD`; the firmware libraries are never replaced.

Two details that matter for playback speed:

- built **with NEON** (asm enabled). Our first build had `--disable-asm` and cost about
  10 ms per frame on VP9 1080p: 35 ms against 25 ms now.
- frame threading, not slice threading, is what the player asks for; on the A53 slice
  threading is catastrophic (VP9 1080p 140 ms against 25).

## Contents

    lib/libavcodec.so.60      10 MB   decoders: H.264, HEVC, VP9, MJPEG, MP3, Opus, FLAC
    lib/libavformat.so.60      3 MB   demuxers: mp4/mkv/webm/mov/hls
    lib/libavutil.so.58      842 kB
    lib/libswscale.so.7      576 kB
    lib/libswresample.so.4    94 kB
    tools/build-ffmpeg.sh           the configure line that produced the above
    tools/deploy.sh                 copy the libraries to a pair of glasses

All binaries are stripped aarch64, built with `zig cc -target aarch64-linux-gnu.2.17`.

## Licensing

FFmpeg is LGPL 2.1 or later; this build is configured with `--disable-gpl --disable-nonfree`,
so no GPL parts are included. Sources are the unmodified FFmpeg 6.1.2 tarball plus
`tools/build-ffmpeg.sh`. Ask for the source archive or rebuild it with that script.

## Deploying to the glasses

    ./tools/deploy.sh            # expects xreal-launcher/tools/glass.sh next to this repo

It copies the five libraries to `/usrdata/opt/ffmpeg60/lib/` and leaves the player package
untouched; the player picks them up through the `LD_PRELOAD` in its `app.conf`.

## Rebuilding

    MBEDTLS_PREFIX=/path/to/mbedtls ./tools/build-ffmpeg.sh

Needs the FFmpeg 6.1.2 tarball unpacked in `./ffmpeg-6.1.2`, `zig`, and an mbedtls prefix
(the player only needs it for HLS over TLS).

## Поддержать проект

Проект делается один, в свободное время и бесплатно. Если он сэкономил вам время —
можно отблагодарить:

- **GitHub Sponsors**: https://github.com/sponsors/davnozdu — разово или ежемесячно
- **PayPal**: https://paypal.me/davnozdu

[![Sponsor](https://img.shields.io/badge/Sponsor-GitHub%20Sponsors-EA4AAA?logo=github&logoColor=white)](https://github.com/sponsors/davnozdu)
