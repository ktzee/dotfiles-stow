function fish_prompt --description 'Show server identity, directory, Git branch and exit status'
    set -l last_status $status
    set -l identity_color green
    set -l marker '>'
    if fish_is_root_user
        set identity_color red
        set marker '#'
    end

    set_color --bold $identity_color
    printf '%s@%s' "$USER" "$hostname"
    set_color normal
    set_color cyan
    printf ' %s' (prompt_pwd)
    set_color normal
    if type -q git
        fish_git_prompt
    end
    if test "$last_status" -ne 0
        set_color red
        printf ' [%s]' "$last_status"
        set_color normal
    end
    printf ' %s ' "$marker"
end
