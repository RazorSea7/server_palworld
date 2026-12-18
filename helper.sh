#!/bin/sh
chown -R 999:999 /pal/Package/Pal/Saved 2>/dev/null || true
exec /bin/sh /pal/Package/PalServer.sh "$@"