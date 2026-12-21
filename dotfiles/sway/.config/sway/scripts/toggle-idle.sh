#!/usr/bin/env bash
#
# toggle-idle.sh - turn hibernating after an idle hour on or off. The bar
# shows which.

set -euo pipefail

readonly idle_seconds=3600

main() {
	if pgrep -x swayidle >/dev/null; then
		pkill -x swayidle
		return
	fi

	swayidle -w timeout "$idle_seconds" 'systemctl hibernate'
}

main
