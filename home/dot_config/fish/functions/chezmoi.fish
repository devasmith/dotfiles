function chezmoi --wraps chezmoi
    if status is-interactive; and contains -- "$argv[1]" apply diff status cat execute-template update init add re-add merge edit verify
        __pass_pat_login; or return 1
    end
    command chezmoi $argv
end
