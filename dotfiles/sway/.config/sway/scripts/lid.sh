#!/usr/bin/env bash
#
# lid.sh - turn the laptop screen off when its lid closes, but only while
# another screen is on, so the session is never left without one.
#
# Usage: lid.sh <laptop output>

set -euo pipefail

readonly laptop_output="${1:?usage: lid.sh <laptop output>}"

main() {
	local active_outputs

	active_outputs=$(swaymsg -t get_outputs | grep -c '"active": true')
	((active_outputs > 1)) || return 0

	swaymsg output "$laptop_output" disable
}

main
