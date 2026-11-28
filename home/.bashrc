#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

# приветствие: один раз в каждом новом окне kitty, если окно достаточно широкое
if [[ -n "$KITTY_WINDOW_ID" && "$FASTFETCH_SHOWN" != "$KITTY_PID:$KITTY_WINDOW_ID" ]] && command -v fastfetch >/dev/null; then
    export FASTFETCH_SHOWN="$KITTY_PID:$KITTY_WINDOW_ID"
    (( $(tput cols 2>/dev/null || echo 0) >= 90 )) && fastfetch
fi
# строка приглашения
command -v starship >/dev/null && eval "$(starship init bash)"
