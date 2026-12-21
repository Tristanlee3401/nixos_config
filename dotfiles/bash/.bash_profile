# Login shells read only this file: give them the same setup as others.
[[ -f ~/.profile ]] && . ~/.profile
[[ -f ~/.bashrc ]] && . ~/.bashrc

# The console autologin (see sway.nix) lands here: start the desktop.
if [[ -z $DISPLAY && $(tty) == /dev/tty1 ]]; then
	exec sway
fi
