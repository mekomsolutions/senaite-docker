#!/bin/bash
set -e

COMMANDS="adduser debug fg foreground help kill logreopen logtail reopen_transcript run show status stop wait"
START="console start restart"

# Fixing permissions for external /data volumes
mkdir -p /data/blobstorage /data/cache /data/filestorage /data/instance /data/log /data/zeoserver
mkdir -p /home/senaite/senaitelims/src
find /data  -not -user senaite -exec chown senaite:senaite {} \+
find /home/senaite -not -user senaite -exec chown senaite:senaite {} \+

# Initializing from environment variables
gosu senaite python /docker-initialize.py

# env vars substitution for any JSON file in /data/ multi-level directory
for f in /data/**/*.json; do
    [ -f "$f" ] || continue
    envsubst < "$f" | sponge "$f"
done

# Opt-in: skip re-running buildout when custom.cfg is unchanged since the last
# successful run (note: plonesite profiles are then not re-applied on restart)
BUILDOUT_STAMP=".custom.cfg.sha256"
if [ -e "custom.cfg" ] && [[ "${BUILDOUT_SKIP_IF_UNCHANGED,,}" == "true" ]] \
  && sha256sum --status -c "$BUILDOUT_STAMP" 2>/dev/null; then
  echo "custom.cfg unchanged, skipping buildout"
elif [ -e "custom.cfg" ]; then
  buildout -c custom.cfg
  sha256sum custom.cfg > "$BUILDOUT_STAMP"
  find /data  -not -user senaite -exec chown senaite:senaite {} \+
  find /home/senaite -not -user senaite -exec chown senaite:senaite {} \+
  gosu senaite python /docker-initialize.py
fi

# ZEO Server
if [[ "$1" == "zeo"* ]]; then
  exec gosu senaite bin/$1 fg
fi

# Instance start
if [[ $START == *"$1"* ]]; then
  exec gosu senaite bin/instance console
fi

# Instance helpers
if [[ $COMMANDS == *"$1"* ]]; then
  exec gosu senaite bin/instance "$@"
fi

# Custom
exec "$@"
