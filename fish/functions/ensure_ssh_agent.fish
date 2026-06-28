function ensure_ssh_agent
    set -gx SSH_AUTH_SOCK $HOME/.ssh/ssh-agent.sock

    ssh-add -l >/dev/null 2>&1
    set -l rc $status

    # ssh-add exits 2 when it cannot contact the agent.
    if test $rc -eq 2
        rm -f $SSH_AUTH_SOCK
        set -l out (ssh-agent -s -a $SSH_AUTH_SOCK)
        set -gx SSH_AGENT_PID (string match -rg 'SSH_AGENT_PID=([0-9]+)' $out)
    end
end
