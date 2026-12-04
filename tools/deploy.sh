#!/bin/sh
# Copies the libraries to the glasses: /usrdata/opt/ffmpeg60/lib/
# Uses xreal-launcher/tools/glass.sh (ssh 169.254.1.1 over USB).
set -e
HERE=$(cd "$(dirname "$0")/.." && pwd)
GLASS=$(cd "$HERE/../xreal-launcher" 2>/dev/null && pwd)/tools/glass.sh
[ -x "$GLASS" ] || { echo "glass.sh not found next to this repo" >&2; exit 1; }
"$GLASS" push "$HERE/lib" >/dev/null
"$GLASS" run 'U=/usrdata/upload'$(echo "$HERE/lib" | sed 's|/Users/[^/]*|/Users/'"$USER"'|')'; \
  mkdir -p /usrdata/opt/ffmpeg60/lib && cp $U/*.so.* /usrdata/opt/ffmpeg60/lib/ && \
  cd /usrdata/opt/ffmpeg60/lib && for f in *.so.*; do ln -sf $f ${f%%.so*}.so; done; ls -l /usrdata/opt/ffmpeg60/lib | sed "s/  */ /g"'
