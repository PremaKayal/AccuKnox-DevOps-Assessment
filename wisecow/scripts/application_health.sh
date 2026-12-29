#!/usr/bin/env bash
set -euo pipefail
URL="${1:-http://localhost:4499}"
if code=$(curl --silent --output /dev/null --location --max-time 10 --write-out '%{http_code}' "$URL"); then
  if [[ "$code" =~ ^2[0-9][0-9]$ ]]; then
    echo "UP: $URL returned HTTP $code"
    exit 0
  fi
  echo "DOWN: $URL returned HTTP $code"
else
  echo "DOWN: $URL did not respond"
fi
exit 1
