#!/usr/bin/env bash
#
# swaybar.sh - print one status line for swaybar, which runs it every
# second.
#
# No set -e: sway stops running the script once it fails, so a field that
# cannot be read must still leave a line printed.

set -uo pipefail

readonly battery="/sys/class/power_supply/BAT0"
readonly low_battery_percent=20

# Disk usage changes slowly: read it at most this often.
readonly disk_cache="${XDG_RUNTIME_DIR:-/tmp}/swaybar_disk"
readonly disk_cache_seconds=30
readonly bytes_per_gib=$((1024 ** 3))

idle() {
	if pgrep -x swayidle >/dev/null; then
		echo "Idle: ON"
		return
	fi
	echo "Idle: OFF"
}

disk() {
	local modified
	local age

	modified=$(stat -c %Y "$disk_cache" 2>/dev/null || echo 0)
	age=$(($(date +%s) - modified))
	if ((age > disk_cache_seconds)); then
		df -B1 / | awk -v gib="$bytes_per_gib" \
			'NR==2 {printf "%.1f/%.1fGiB", $3/gib, $2/gib}' >"$disk_cache"
	fi
	echo "Disk: $(<"$disk_cache")"
}

wifi() {
	local network

	network=$(nmcli -t -f active,ssid dev wifi | grep '^yes' | cut -d: -f2)
	echo "Wi-Fi: ${network:-Disconnected}"
}

# Prints "<label>: <volume>%", or "<label>: [MUTED]".
volume() {
	local label=$1
	local device=$2
	local info

	info=$(wpctl get-volume "$device")
	if [[ $info == *"[MUTED]"* ]]; then
		echo "$label: [MUTED]"
		return
	fi
	echo "$label: $(awk '{print int($2 * 100)}' <<<"$info")%"
}

brightness() {
	echo "Bright: $(($(brightnessctl get) * 100 / $(brightnessctl max)))%"
}

# Blinks when low and discharging: blank on every other second.
battery() {
	local capacity
	local status
	local sign=""

	capacity=$(<"${battery}/capacity")
	status=$(<"${battery}/status")

	case "$status" in
	Charging) sign="↑" ;;
	Discharging) sign="↓" ;;
	esac

	if [[ $status == Discharging ]] &&
		((capacity < low_battery_percent && $(date +%s) % 2)); then
		echo "Bat:     "
		return
	fi
	echo "Bat: ${sign}${capacity}%"
}

main() {
	printf '%s  %s  %s  %s %s  %s  %s  %s\n' \
		"$(idle)" \
		"$(disk)" \
		"$(wifi)" \
		"$(volume Vol @DEFAULT_AUDIO_SINK@)" \
		"$(volume Mic @DEFAULT_AUDIO_SOURCE@)" \
		"$(brightness)" \
		"$(battery)" \
		"$(date +'%A %Y-%m-%d %H:%M')"
}

main
