#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='eza --icons=always --color=auto --hyperlink --group-directories-first'
    alias tree='eza --tree --icons=always --color=auto --hyperlink'
    alias dir='dir --color=auto'
    alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# more hany aliases, that have nothing to do with colors.
if command -v nvim >/dev/null 2>&1
then
	alias vim='nvim'
fi

# set nvim as the default editor
if command -v nvim >/dev/null 2>&1
then
	export EDITOR='nvim'
	export VISUAL='nvim'
fi

# Don't remember probably important and might have to do something with ./.bashrc-funtions
PS1='\[\e[1;34m\]\u\[\e[m\]@\[\e[1;34m\]\h\[\e[m\]:\W \$ '

# New commands
# alias ll='eza --icons=always  --color=auto --hyperlink --group-directories-first -lh'
# alias la='eza --icons=always  --color=auto --hyperlink --group-directories-first -lahg'
# alias lga='eza --icons=always  --color=auto --hyperlink --group-directories-first -lahg --git'
# alias lg='eza --icons=always  --color=auto --hyperlink --group-directories-first -lh --git'
alias la='eza --icons=always  --color=auto --hyperlink --group-directories-first -lahg --git'
alias ll='eza --icons=always  --color=auto --hyperlink --group-directories-first -lh --git'
alias order66='sudo pacman -Qtdq | sudo pacman -Rn - && echo "Execute again, until nothing is left"'
# alias startup='archnews && sudo pacman -Syu && startx'
alias startup='update-function && systemctl --user start sway.service'
alias better-shutdown='update-function && shutdown'
alias ram='sudo ~/scrtips/Better-RAM-Checker.sh'
# `git fad` holt die neuesten Updates (z.B. AUR-PKGBUILD) und zeigt den Unterschied zu lokalen Änderungen, ohne sie zu löschen. `git restore .` wendet es dann an.
#git config --global alias.fad "!git fetch && git reset FETCH_HEAD && git diff -R"
#	ersetzt durch die bessere version von nacheinander erst ```git fetch``` dann ```git diff FETCH_HEAD```

# Modefied commands
alias reboot='sudo reboot now' 
alias shutdown='shutdown now' 
alias ssh='kitty +kitten ssh -Y'
alias clear='clear && fastfetch -c /home/hamath/.config/fastfetch/clear-config.jsonc'
alias rm='rm -I'

# Displays fastfetch -c /home/hamath/.config/fastfetch/clear-config.jsonc in new terminal
fastfetch -c /home/hamath/.config/fastfetch/clear-config.jsonc

# source the functions-file
source ~/.bashrc-functions

# für Powerline
#powerline-daemon -q
#POWERLINE_BASH_CONTINUATION=1
#POWERLINE_BASH_SELECT=1
#. /usr/share/powerline/bindings/bash/powerline.sh

# source the powerline activation conditions (like only in Kitty but not in other terminals or the TTY)
source ~/.bashrc-powerline
