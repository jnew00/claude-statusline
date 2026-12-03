#!/bin/bash
# Entry point for settings.json statusLine.command; execs the HUD.
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$DIR/statusline-with-usage.sh"
