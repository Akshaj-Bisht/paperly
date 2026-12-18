#!/bin/sh
set -eu
trunk build --release --locked
sed -i 's|</body>|<script src="/web/offline.js"></script></body>|' dist/index.html
python3 scripts/cache.py
