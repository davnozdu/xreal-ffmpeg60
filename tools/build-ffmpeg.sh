#!/bin/sh
# Builds the private FFmpeg 6.1 that sits in /usrdata/opt/ffmpeg60 on the glasses.
# The stock library in the firmware is 6.0 without VP9 at all, and the first build we
# shipped had --disable-asm, i.e. no NEON: VP9 1080p decoded at 35 ms a frame instead of
# 25. This recipe is the one the player is measured against.
#
# Needs: zig (for the aarch64 cross compiler), an mbedtls prefix with headers and libs.
# Set MBEDTLS_PREFIX to it. Output lands in $PREFIX, which is copied to the device as
# /usrdata/opt/ffmpeg60.
set -e
SRC=${SRC:-ffmpeg-6.1.2}
PREFIX=${PREFIX:-/usrdata/opt/ffmpeg60}
MBEDTLS_PREFIX=${MBEDTLS_PREFIX:?set MBEDTLS_PREFIX to an mbedtls install}
DAV1D_PREFIX=${DAV1D_PREFIX:-}
CC=${CC:-zig cc -target aarch64-linux-gnu.2.17}
NM=${NM:-/opt/homebrew/opt/llvm/bin/llvm-nm}
STRIP=${STRIP:-/opt/homebrew/opt/llvm/bin/llvm-strip}

EXTRA_CFG=""
EXTRA_CFLAGS="-I$MBEDTLS_PREFIX/include -O3 -mcpu=cortex_a53"
EXTRA_LDFLAGS="-L$MBEDTLS_PREFIX/lib"
if [ -n "$DAV1D_PREFIX" ]; then
  export PKG_CONFIG_PATH="$DAV1D_PREFIX/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
  EXTRA_CFG="--enable-libdav1d --enable-decoder=libdav1d --enable-parser=av1"
  EXTRA_CFLAGS="$EXTRA_CFLAGS -I$DAV1D_PREFIX/include"
  EXTRA_LDFLAGS="$EXTRA_LDFLAGS -L$DAV1D_PREFIX/lib"
fi

HERE=$(cd "$(dirname "$0")/.." && pwd)
cd "$SRC"
# HEVC parser: 16 bytes at a time instead of one (a third of the player's CPU in a game).
patch -p1 -N < "$HERE/patches/hevc-parser-neon.patch"
./configure \
  --prefix="$PREFIX" --target-os=linux --arch=aarch64 --enable-cross-compile \
  --cc="$CC" --cxx="${CC% cc} c++" --ar='zig ar' --ranlib='zig ranlib' \
  --nm="$NM" --strip="$STRIP" \
  --enable-shared --disable-static --enable-pic --disable-doc --disable-programs --enable-version3 \
  --disable-avdevice --disable-avfilter --disable-postproc \
  --disable-everything \
  --enable-decoder=h264,hevc,vp9,vp8,mpeg4,mpeg2video,mjpeg,aac,aac_latm,opus,mp3,mp2,ac3,eac3,vorbis,flac,pcm_s16le,pcm_s16be,pcm_s24le,pcm_f32le,subrip,ass,webvtt,dca,truehd,mlp,alac,pcm_bluray \
  --enable-demuxer=mov,matroska,hls,mpegts,avi,flv,mp3,ogg,wav,flac,image2,mjpeg,srt,ass,webvtt \
  --enable-parser=h264,hevc,vp9,vp8,mpeg4video,mpegvideo,mjpeg,aac,aac_latm,opus,mpegaudio,ac3,vorbis,flac,dca,mlp \
  --enable-bsf=h264_mp4toannexb,hevc_mp4toannexb,aac_adtstoasc,vp9_superframe,av1_metadata \
  --enable-protocol=file,http,https,tls,tcp,udp,crypto,pipe,data \
  --disable-bzlib --disable-zlib --disable-lzma --disable-iconv --disable-libopenjpeg \
  --disable-libopenh264 --disable-libvorbis --disable-libopus --disable-libx264 \
  --disable-libx265 --disable-libvpx --disable-libmp3lame --disable-libfdk-aac \
  --disable-libaom --disable-libwebp --disable-libsvtav1 \
  --disable-vaapi --disable-vdpau --disable-vulkan --disable-cuda --disable-cuvid \
  --disable-libxcb --disable-libxcb-shm --disable-libxcb-shape --disable-libxcb-xfixes \
  --disable-alsa --disable-libpulse --disable-sdl2 --disable-gpl --disable-nonfree \
  --enable-mbedtls $EXTRA_CFG \
  --extra-cflags="$EXTRA_CFLAGS" \
  --extra-ldflags="$EXTRA_LDFLAGS"
# Newer zig has no sys/sysctl.h although configure finds the function.
sed -i.bak 's/^#define HAVE_SYSCTL 1/#define HAVE_SYSCTL 0/' config.h
make -j8
make install
# What the player needs out of it: libavformat.so.60, libavcodec.so.60, libavutil.so.58,
# libswresample.so.4, libswscale.so.7. The player loads them with LD_PRELOAD (see the
# player package's app.conf), so the firmware libraries stay untouched.
echo "installed into $PREFIX"
