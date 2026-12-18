export EDITOR="vim"
GPG_TTY="$(tty)"
export GPG_TTY
export PATH="$HOME/.local/bin:$PATH"

# Commands that should be applied only for interactive shells.
[[ $- == *i* ]] || return

HISTFILESIZE=100000
HISTSIZE=10000
shopt -s histappend

shopt -s extglob
shopt -s globstar
shopt -s checkjobs

PS1='[\u@\h : \d, \A \w]\$'

alias -- ..='cd ..'
alias -- bud6='bluetoothctl -- power on && bluetoothctl -- connect 00:BB:43:93:3F:1A'
alias -- ls='ls -ap --color=never'
alias -- mkdir='mkdir -p'
alias -- tree='tree -n'

cd() {
        builtin cd "$@" &&
                ls -ap --color=never
}

if [[ ! -v BASH_COMPLETION_VERSINFO ]]; then
        . "/nix/store/ddx31zimy1garpjwvwy800l5kxf0jms9-bash-completion-2.18.0/etc/profile.d/bash_completion.sh"
fi

eval "$(direnv hook bash)"
eval "$(fzf --bash)"
