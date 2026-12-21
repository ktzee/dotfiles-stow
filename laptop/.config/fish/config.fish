source /usr/share/cachyos-fish-config/cachyos-config.fish
source /home/ktz/.config/fish/conf.d/mise.fish
source /home/ktz/.config/fish/alias.fish

set -gx BROWSER brave
# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end

set -x SSH_AUTH_SOCK (gpgconf --list-dirs agent-ssh-socket)
set -x GPG_TTY (tty)
set -gx QT_IM_MODULE fcitx
set -gx XMODIFIERS @im=fcitx
gpgconf --launch gpg-agent
gpg-connect-agent updatestartuptty /bye >/dev/null 2>&1

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/tmp/google-cloud-sdk/path.fish.inc' ]; . '/tmp/google-cloud-sdk/path.fish.inc'; end

# Added by LM Studio CLI (lms)
set -gx PATH $PATH /home/ktz/.lmstudio/bin
# End of LM Studio CLI section


# Added by Antigravity CLI installer
set -gx PATH "/home/ktz/.local/bin" $PATH

# Hermes Agent command
fish_add_path "$HOME/.local/bin"

if not set -q SSH_CONNECTION
    set -gx SSH_AUTH_SOCK "$XDG_RUNTIME_DIR/ssh-agent.socket"
end

if isatty stdin
    set -gx GPG_TTY (tty)
end
