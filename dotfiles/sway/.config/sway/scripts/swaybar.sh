#!/bin/sh

# Gather info
b_curr=$(brightnessctl get)
b_max=$(brightnessctl max)
brightness=$((b_curr * 100 / b_max))
capacity=$(cat /sys/class/power_supply/BAT0/capacity)
status=$(cat /sys/class/power_supply/BAT0/status)
datetime=$(date +'%A %Y-%m-%d %H:%M')

if pgrep swayidle >/dev/null; then
	idle_status="Idle: ON"
else
	idle_status="Idle: OFF"
fi

cache_file="/tmp/swaybar_disk_cache"

if [ ! -f "$cache_file" ] || [ $(($(date +%s) - $(stat -c %Y "$cache_file" 2>/dev/null || echo 0))) -gt 30 ]; then
	df -B1 / | awk 'NR==2 {printf "%.1f/%.1fGiB", $3/1024^3, $2/1024^3}' >"$cache_file"
fi
storage=$(cat "$cache_file")

wifi=$(nmcli -t -f active,ssid dev wifi | grep '^yes' | cut -d: -f2)

# cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print int($2)}')

# ram_usage=$(free -h | awk 'NR==2 {print $3 "/" $2}')

volume_info=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
if echo "$volume_info" | grep -q '\[MUTED\]'; then
	volume_display="Vol: [MUTED]"
else
	volume=$(echo "$volume_info" | awk '{print int($2 * 100)}')
	volume_display="Vol: ${volume}%"
fi

mic_info=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@)
if echo "$mic_info" | grep -q '\[MUTED\]'; then
	mic_display="Mic: [MUTED]"
else
	mic_volume=$(echo "$mic_info" | awk '{print int($2 * 100)}')
	mic_display="Mic: ${mic_volume}%"
fi

if [ "$status" = "Charging" ]; then
	sign="↑"
elif [ "$status" = "Discharging" ]; then
	sign="↓"
else
	sign=""
fi

bat_display="Bat: ${sign}${capacity}%"
if [ "$capacity" -lt 20 ] && [ "$status" = "Discharging" ]; then
	seconds=$(date +%s)
	[ $((seconds % 2)) -ne 0 ] && bat_display="Bat:     "
fi

echo "$idle_status  Disk: $storage  Wi-Fi: ${wifi:-Disconnected}  $volume_display $mic_display  Bright: $brightness%  $bat_display  $datetime"

# CPU: ${cpu_usage}%  RAM: $ram_usage
