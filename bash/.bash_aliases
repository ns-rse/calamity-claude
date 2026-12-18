alias grep='grep -n --colour=auto'
alias egrep='grep -E -n --colour=auto'
alias fgrep='grep -F -n --colour=auto'
alias diff='colordiff'
alias tree='tree -afhD'
alias bc='bc -l'
alias ip='ip -c'
alias l='ls -lha'
alias restart_emacs='sudo rc-service emacs.neil restart'
alias ymd='date +%Y%m%d'
alias ymdhm='date +%Y%m%d%H%M'
alias ymdhms='date +%Y%m%d%H%M%S'
# https://wizardzines.com/comics/ps-1/
alias ps='ps aux'
alias brg='batgrep'
alias glod='git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset"'
alias glods='git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset" --date=short'

# Disk usage
du1() {
    du -h --max-depth=1 "$@" | sort -h
}

# Create a new directory and enter it
mkcd() {
    mkdir -p "$@"
    cd "$_" # || exit
}
