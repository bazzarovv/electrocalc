#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ -f ../web/index.html ]; then
  mkdir -p web
  cp ../web/index.html web/index.html
fi
test -s web/index.html || { echo "Missing web/index.html" >&2; exit 1; }
echo "Offline HTML resource ready."
