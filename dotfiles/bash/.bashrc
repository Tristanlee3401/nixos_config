export EDITOR="vim"

# Commands that should be applied only for interactive shells.
[[ $- == *i* ]] || return

HISTFILESIZE=100000
HISTSIZE=10000
shopt -s histappend

shopt -s extglob
shopt -s globstar
shopt -s checkjobs

alias -- ..='cd ..'
alias -- ls='ls -ap --color=never'
alias -- mkdir='mkdir -p'
alias -- tree='tree -n'

# Turn Bluetooth on and connect the device called bud6.
bud6() {
	local address="00:BB:43:93:3F:1A"

	bluetoothctl -- power on &&
		bluetoothctl -- connect "$address"
}

cd() {
	builtin cd "$@" &&
		ls -ap --color=never
}

eval "$(direnv hook bash)"
eval "$(fzf --bash)"
