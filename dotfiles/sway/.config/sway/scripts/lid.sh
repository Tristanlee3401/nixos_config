#!/usr/bin/env bash
if [ "$(swaymsg -t get_outputs | grep -c '"active": true')" -gt 1 ]; then
	swaymsg output eDP-1 disable
fi
