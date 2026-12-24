#!/bin/bash
set -euo pipefail
marker="run-$BUILD_NUMBER-$(date +%s)"
curl -fsS --retry 90 --retry-delay 3 --retry-all-errors \
  -H 'Content-Type: application/json' -d "{\"pipeline\":\"$marker\"}" localhost:5050/
curl -fsS "localhost:8081/$marker" | jq -e '.product'
test "$(curl -s -o /dev/null -w '%{http_code}' localhost:8081/fail)" = 500
bash ship.sh
for i in {1..45}; do
  if curl -fsS "localhost:9200/shop-events/_count?q=route.keyword:%22%2F$marker%22" |
    jq -e '.count > 0'; then exit 0; fi
  sleep 2
done
exit 1
