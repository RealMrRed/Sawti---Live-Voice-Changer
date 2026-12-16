#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh ./setup.sh --check-license
py="runtime/$(uname -s)-$(uname -m)/bin/python"
if [ ! -x "$py" ]; then
    echo "Run sh setup.sh first." >&2
    exit 1
fi
case "${1:-}" in
    --cli) shift; exec "$py" -c 'from sawti.cli import main; main()' "$@" ;;
    --phone) exec "$py" -u -c 'from sawti.cable_stream import run; run()' ;;
    *) exec "$py" -c 'from sawti.launcher import main; main()' "$@" ;;
esac
