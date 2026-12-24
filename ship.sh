#!/bin/bash
set -euo pipefail
docker compose logs --no-color --no-log-prefix --tail 100 "$@" orders catalog |
  jq --unbuffered -Rc 'fromjson? | select(.app != null)' |
  while IFS= read -r event; do
    curl -fsS -H 'Content-Type: application/json' -d "$event" localhost:5050/
  done
