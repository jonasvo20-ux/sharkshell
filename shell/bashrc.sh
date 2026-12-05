# ── rice ──────────────────────────────────────────
command -v starship >/dev/null && eval "$(starship init bash)"
[[ $TERM == xterm-kitty && -z $FASTFETCH_SHOWN ]] && { export FASTFETCH_SHOWN=1; fastfetch; }
alias ff='fastfetch'
alias icat='kitty +kitten icat'
[[ -n $WELCOME_BANNER ]] && { unset WELCOME_BANNER; figlet -w 200 "welcome sir"; }
