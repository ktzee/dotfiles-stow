function dev-mount
    mkdir -p ~/git/vm-projects

    if not mountpoint -q ~/git/vm-projects
        sshfs nix-agent:/home/agent/workspace/projects ~/git/vm-projects \
                        -o reconnect,ServerAliveInterval=15,ServerAliveCountMax=3 \
                        -o idmap=user,nosuid,nodev \
                        -o dir_cache=no,direct_io \
                        -o attr_timeout=0,entry_timeout=0,negative_timeout=0
    end
end
