#!/bin/bash
set -euo pipefail
curl -fsS --retry 20 --retry-delay 2 --retry-all-errors localhost:8081/ |
  jq -e --arg t "$TAG" '.release == $t and has("product")'
