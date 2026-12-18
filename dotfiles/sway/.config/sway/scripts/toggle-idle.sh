#!/bin/sh
if pgrep -x swayidle >/dev/null; then
	pkill -x swayidle
else
	swayidle -w \
		timeout 3600 'systemctl hibernate'
fi
