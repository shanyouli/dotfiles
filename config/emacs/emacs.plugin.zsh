#!/usr/bin/env zsh

# clear scrollback
if [[ -n $INSIDE_EMACS ]]; then
    DISABLE_AUTO_TITLE="true"
    if [[ "$INSIDE_EMACS" == 'vterm' ]]; then

        _source $EMACS_VTERM_PATH/etc/emacs-vterm-zsh.sh

        vterm_printf() {
            if [ -n "$TMUX" ] && ([ "${TERM%%-*}" = "tmux" ] || [ "${TERM%%-*}" = "screen" ]); then
                # Tell tmux to pass the escape sequences through
                printf "\ePtmux;\e\e]%s\007\e\\" "$1"
            elif [ "${TERM%%-*}" = "screen" ]; then
                # GNU screen (screen, screen-256color, screen-256color-bce)
                printf "\eP\e]%s\007\e\\" "$1"
            else
                printf "\e]%s\e\\" "$1"
            fi
        }

        function vterm_prompt_end() {
            vterm_printf "51;A$(whoami)@$(hostname):$(pwd)"
        }

        setopt PROMPT_SUBST
        PROMPT=$PROMPT'%{$(vterm_prompt_end)%}'

        alias clear='vterm_printf "51;Evterm-clear-scrollback";tput clear'
        alias reset='vterm_printf "51;Evterm-clear-scrollback";tput clear'

        # 本地机器
        vterm_set_directory() {
            functions vterm_cmd >/dev/null && vterm_cmd update-pwd "$PWD/"
        }
        autoload -U add-zsh-hook
        add-zsh-hook -Uz chpwd (){ vterm_set_directory }
    fi
elif [[ -n "$EAT_SHELL_INTEGRATION_DIR" ]]; then
     source "$EAT_SHELL_INTEGRATION_DIR/zsh"
fi

function emacsclient() {
    local name="emacs"
    if [[ $(uname) == Darwin ]]; then
        name="Emacs"
    fi
    local sock_file=$(lsof -c $name | grep main | tr -s " " | cut -d' ' -f8)
    if [[ $sock_file == "" ]]; then
        sock_file=$(lsof -c $name | grep server | tr -s " " | cut -d' ' -f8)
    fi
    local _arg=""
    if [[ $sock_file != "" ]]; then
        command emacsclient -s $sock_file $@
    else
        command emacsclient $@
    fi
}

alias ec=emacsclient
alias ecn="emacsclient -nw"
alias ecc="emacsclient -n -c"

ecalc() { emacs -Q --batch --eval "(princ (concat (calc-eval \"${*}\") \"\\n\"))" }
