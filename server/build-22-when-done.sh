#!/bin/bash
# Wait for the 23.2 build and the 22.2 sync to finish, then build 22.2.
set -u
while pgrep -f "android/lineage-23/out/soong_ui" >/dev/null \
   || pgrep -f "lineage-22/.repo/repo/main.py" >/dev/null; do
    sleep 120
done
echo "== 23.2 build and 22.2 sync are done, starting 22.2 build"
exec bash "$(dirname "$0")/build-22.sh"
