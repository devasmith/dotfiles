function dotfiles-pull --wraps dotfiles-pull
    if status is-interactive
        __pass_pat_login; or return 1
    end
    command dotfiles-pull $argv
end
