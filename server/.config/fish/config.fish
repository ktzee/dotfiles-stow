# Keep noninteractive SSH commands quiet and preserve forwarded agents.
status is-interactive; or return

set -g fish_greeting ''

if type -q systemctl
    alias svc 'systemctl status'
end
if type -q journalctl
    alias logs 'journalctl -fu'
end
if type -q docker
    alias dps 'docker ps'
end
if type -q ss
    alias ports 'ss -lntu'
end
alias disks 'df -h'
alias usage 'du -sh'

# Keep host-specific preferences outside the Stow checkout.
if test -f "$HOME/.config/server-local.fish"
    source "$HOME/.config/server-local.fish"
end
