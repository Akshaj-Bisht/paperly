#!/bin/sh
set -eu
python3 -m http.server 8097 --directory dist --bind 127.0.0.1 &
server=$!
trap 'kill "$server"' EXIT
OFFLINE=1 node tests/editor.mjs "$@"
